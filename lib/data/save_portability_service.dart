import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../domain/bignum.dart';
import '../domain/formulas.dart';
import '../domain/path_id.dart';
import 'app_database.dart';

class SaveImportException implements Exception {
  const SaveImportException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'SaveImportException($code): $message';
}

/// Versioned, SHA-256 checksummed JSON export/import (`specs.md §4.3`, `docs/SECURITY.md §3.4`).
class SavePortabilityService {
  const SavePortabilityService._();

  static const int currentSchemaVersion = 1;
  static const int maxImportBytes = 262144; // 256 KB
  static const Set<String> _allowedThemeModes = <String>{
    'light',
    'dark',
    'system',
  };
  static final RegExp _sha256HexPattern = RegExp(r'^[0-9a-fA-F]{64}$');

  static Future<String> exportSave(
    AppDatabase db, {
    int? exportedAtEpochMs,
  }) async {
    final snapshot = await db.transaction(() async {
      final profile = await db.getProfile();
      final paths = await db.getAllPaths();
      final materials = await db.getAllMaterials();
      final sockets = await db.getAllSockets();
      final strokes = await db.getAllStrokes();

      return <String, Object?>{
        'profile': <String, Object?>{
          'id': profile.id,
          'currentFloor': profile.currentFloor,
          'highestFloor': profile.highestFloor,
          'floorKills': profile.floorKills,
          'autoAdvance': profile.autoAdvance,
          'activePathId': profile.activePathId,
          'lastEpochMs': profile.lastEpochMs,
          'dpsCachedMantissa': profile.dpsCachedMantissa,
          'dpsCachedExponent': profile.dpsCachedExponent,
          'expPerSecMantissa': profile.expPerSecMantissa,
          'expPerSecExponent': profile.expPerSecExponent,
          'avgKillSeconds': profile.avgKillSeconds,
          'reduceFlash': profile.reduceFlash,
          'hapticsEnabled': profile.hapticsEnabled,
          'themeMode': profile.themeMode,
        },
        'paths': paths
            .map(
              (p) => <String, Object?>{
                'pathId': p.pathId,
                'currentLevel': p.currentLevel,
                'expMantissa': p.expMantissa,
                'expExponent': p.expExponent,
                'statLevel': p.statLevel,
                'isMastered': p.isMastered,
                'masteredAtEpochMs': p.masteredAtEpochMs,
              },
            )
            .toList(growable: false),
        'materials': materials
            .map(
              (m) => <String, Object?>{
                'materialId': m.materialId,
                'amountMantissa': m.amountMantissa,
                'amountExponent': m.amountExponent,
              },
            )
            .toList(growable: false),
        'sockets': sockets
            .map(
              (s) => <String, Object?>{
                'socketIndex': s.socketIndex,
                'equippedPathUltimate': s.equippedPathUltimate,
              },
            )
            .toList(growable: false),
        'strokes': strokes
            .map(
              (st) => <String, Object?>{
                'strokeId': st.strokeId,
                'sourcePathId': st.sourcePathId,
                'drawOrder': st.drawOrder,
                'isVisible': st.isVisible,
              },
            )
            .toList(growable: false),
      };
    });

    final checksum = _computeChecksum(snapshot);
    final envelope = <String, Object?>{
      'schemaVersion': currentSchemaVersion,
      'exportedAtEpochMs':
          exportedAtEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch,
      'checksumSha256': checksum,
      'payload': snapshot,
    };
    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// Validates [rawJson] completely before opening a database write transaction.
  static Future<void> importSave(AppDatabase db, String rawJson) async {
    if (utf8.encode(rawJson).length > maxImportBytes) {
      throw const SaveImportException(
        'payload_too_large',
        'Save payload exceeds 256 KB limit.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw SaveImportException('invalid_json', 'Malformed JSON: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const SaveImportException(
        'invalid_json',
        'Root JSON value must be an object.',
      );
    }

    final schemaVersion = decoded['schemaVersion'];
    if (schemaVersion is! int || schemaVersion != currentSchemaVersion) {
      throw SaveImportException(
        'unsupported_schema',
        'Unsupported schemaVersion: $schemaVersion.',
      );
    }

    final checksum = decoded['checksumSha256'];
    if (checksum is! String || !_sha256HexPattern.hasMatch(checksum)) {
      throw const SaveImportException(
        'invalid_checksum_format',
        'Missing or malformed SHA-256 checksum.',
      );
    }

    final payload = decoded['payload'];
    if (payload is! Map<String, dynamic>) {
      throw const SaveImportException(
        'invalid_payload',
        'Missing or invalid payload object.',
      );
    }

    final expectedChecksum = _computeChecksum(payload);
    if (checksum.toLowerCase() != expectedChecksum) {
      throw const SaveImportException(
        'checksum_mismatch',
        'Save checksum does not match payload.',
      );
    }

    final profileMap = _requireMap(payload, 'profile');
    final pathsList = _requireList(payload, 'paths');
    final materialsList = _requireList(payload, 'materials');
    final socketsList = _requireList(payload, 'sockets');
    final strokesList = _requireList(payload, 'strokes');

    final profileCompanion = _validateProfile(profileMap);
    final highestFloor = profileCompanion.highestFloor.value;

    final pathResult = _validatePaths(pathsList);
    final materialCompanions = _validateMaterials(materialsList);
    final socketCompanions = _validateSockets(
      socketsList,
      masteredPaths: pathResult.masteredPaths,
      highestFloor: highestFloor,
    );
    final strokeCompanions = _validateStrokes(strokesList);

    await db.transaction(() async {
      await db.delete(db.disciplineSockets).go();
      await db.delete(db.equippedStrokes).go();
      await db.delete(db.inventoryMaterials).go();
      await db.delete(db.pathMasteries).go();
      await db.delete(db.playerProfiles).go();

      await db.into(db.playerProfiles).insert(profileCompanion);
      for (final p in pathResult.companions) {
        await db.into(db.pathMasteries).insert(p);
      }
      for (final m in materialCompanions) {
        await db.into(db.inventoryMaterials).insert(m);
      }
      for (final s in socketCompanions) {
        await db.into(db.disciplineSockets).insert(s);
      }
      for (final st in strokeCompanions) {
        await db.into(db.equippedStrokes).insert(st);
      }
    });
  }

  static String _computeChecksum(Map<String, Object?> payload) {
    final canonicalJson = jsonEncode(_canonicalize(payload));
    return sha256.convert(utf8.encode(canonicalJson)).toString();
  }

  static Object? _canonicalize(Object? value) {
    if (value is Map) {
      final sortedKeys = value.keys.map((k) => k.toString()).toList()..sort();
      return <String, Object?>{
        for (final k in sortedKeys) k: _canonicalize(value[k]),
      };
    }
    if (value is List) {
      return value.map(_canonicalize).toList(growable: false);
    }
    return value;
  }

  static PlayerProfilesCompanion _validateProfile(Map<String, dynamic> map) {
    final activePathId = _requireString(map, 'activePathId');
    if (pathIdFromString(activePathId) == null) {
      throw SaveImportException(
        'invalid_path_id',
        'Unknown activePathId: $activePathId',
      );
    }

    final currentFloor = _requireInt(map, 'currentFloor');
    final highestFloor = _requireInt(map, 'highestFloor');
    final floorKills = _requireInt(map, 'floorKills');
    final lastEpochMs = _requireInt(map, 'lastEpochMs');
    if (currentFloor < 1 || highestFloor < currentFloor) {
      throw const SaveImportException(
        'invalid_floor',
        'Floors must satisfy 1 <= currentFloor <= highestFloor.',
      );
    }
    if (floorKills < 0 || floorKills >= kKillsPerFloor) {
      throw const SaveImportException(
        'invalid_floor_kills',
        'floorKills must be in 0..9.',
      );
    }
    if (lastEpochMs < 0) {
      throw const SaveImportException(
        'invalid_timestamp',
        'lastEpochMs must be >= 0.',
      );
    }

    final dps = _requireBigNum(map, 'dpsCachedMantissa', 'dpsCachedExponent');
    final expPerSec = _requireBigNum(
      map,
      'expPerSecMantissa',
      'expPerSecExponent',
    );
    final avgKillSeconds = _requireDouble(map, 'avgKillSeconds');
    if (!avgKillSeconds.isFinite || avgKillSeconds <= 0.0) {
      throw const SaveImportException(
        'invalid_avg_kill_seconds',
        'avgKillSeconds must be finite and > 0.',
      );
    }

    final themeMode = _requireString(map, 'themeMode');
    if (!_allowedThemeModes.contains(themeMode)) {
      throw SaveImportException(
        'invalid_theme_mode',
        'Unsupported themeMode: $themeMode',
      );
    }

    return PlayerProfilesCompanion.insert(
      id: const Value(1),
      currentFloor: Value(currentFloor),
      highestFloor: Value(highestFloor),
      floorKills: Value(floorKills),
      autoAdvance: Value(_requireBool(map, 'autoAdvance')),
      activePathId: Value(activePathId),
      lastEpochMs: lastEpochMs,
      dpsCachedMantissa: Value(dps.mantissa),
      dpsCachedExponent: Value(dps.exponent),
      expPerSecMantissa: Value(expPerSec.mantissa),
      expPerSecExponent: Value(expPerSec.exponent),
      avgKillSeconds: Value(avgKillSeconds),
      reduceFlash: Value(_requireBool(map, 'reduceFlash')),
      hapticsEnabled: Value(_requireBool(map, 'hapticsEnabled')),
      themeMode: Value(themeMode),
    );
  }

  static ({List<PathMasteriesCompanion> companions, Set<String> masteredPaths})
  _validatePaths(List<dynamic> list) {
    if (list.length != PathId.values.length) {
      throw const SaveImportException(
        'invalid_paths_count',
        'paths must contain all 6 launch Paths.',
      );
    }

    final seen = <String>{};
    final mastered = <String>{};
    final companions = <PathMasteriesCompanion>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_path_entry',
          'Each path entry must be an object.',
        );
      }
      final pathId = _requireString(item, 'pathId');
      if (pathIdFromString(pathId) == null || !seen.add(pathId)) {
        throw SaveImportException(
          'invalid_path_id',
          'Invalid or duplicate pathId: $pathId',
        );
      }
      final currentLevel = _requireInt(item, 'currentLevel');
      if (currentLevel < 1 || currentLevel > kMaxPathLevel) {
        throw const SaveImportException(
          'invalid_path_level',
          'currentLevel must be in 1..100.',
        );
      }
      final statLevel = _requireInt(item, 'statLevel');
      if (statLevel < 0) {
        throw const SaveImportException(
          'invalid_stat_level',
          'statLevel must be >= 0.',
        );
      }
      final exp = _requireBigNum(item, 'expMantissa', 'expExponent');
      final isMastered = _requireBool(item, 'isMastered');
      if (isMastered && currentLevel != kMaxPathLevel) {
        throw const SaveImportException(
          'invalid_mastery_state',
          'Mastered paths must be at level 100.',
        );
      }
      final masteredAtRaw = item['masteredAtEpochMs'];
      if (masteredAtRaw != null &&
          (masteredAtRaw is! int || masteredAtRaw < 0)) {
        throw const SaveImportException(
          'invalid_timestamp',
          'masteredAtEpochMs must be null or >= 0.',
        );
      }

      if (isMastered) mastered.add(pathId);

      companions.add(
        PathMasteriesCompanion.insert(
          pathId: pathId,
          currentLevel: Value(currentLevel),
          expMantissa: Value(exp.mantissa),
          expExponent: Value(exp.exponent),
          statLevel: Value(statLevel),
          isMastered: Value(isMastered),
          masteredAtEpochMs: Value(masteredAtRaw as int?),
        ),
      );
    }

    return (companions: companions, masteredPaths: mastered);
  }

  static List<InventoryMaterialsCompanion> _validateMaterials(
    List<dynamic> list,
  ) {
    if (list.length != PathId.values.length) {
      throw const SaveImportException(
        'invalid_materials_count',
        'materials must contain all 6 Path materials.',
      );
    }

    final seen = <String>{};
    final companions = <InventoryMaterialsCompanion>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_material_entry',
          'Each material entry must be an object.',
        );
      }
      final materialId = _requireString(item, 'materialId');
      if (pathIdFromMaterialId(materialId) == null || !seen.add(materialId)) {
        throw SaveImportException(
          'invalid_material_id',
          'Invalid or duplicate materialId: $materialId',
        );
      }
      final amount = _requireBigNum(item, 'amountMantissa', 'amountExponent');
      companions.add(
        InventoryMaterialsCompanion.insert(
          materialId: materialId,
          amountMantissa: Value(amount.mantissa),
          amountExponent: Value(amount.exponent),
        ),
      );
    }

    return companions;
  }

  static List<DisciplineSocketsCompanion> _validateSockets(
    List<dynamic> list, {
    required Set<String> masteredPaths,
    required int highestFloor,
  }) {
    if (list.length != kSocketUnlockFloors.length) {
      throw const SaveImportException(
        'invalid_sockets_count',
        'sockets must contain exactly 5 socket entries.',
      );
    }

    final seenIndices = <int>{};
    final equippedUltimates = <String>{};
    final companions = <DisciplineSocketsCompanion>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_socket_entry',
          'Each socket entry must be an object.',
        );
      }
      final index = _requireInt(item, 'socketIndex');
      if (index < 0 ||
          index >= kSocketUnlockFloors.length ||
          !seenIndices.add(index)) {
        throw SaveImportException(
          'invalid_socket_index',
          'Invalid or duplicate socketIndex: $index',
        );
      }
      final ult = item['equippedPathUltimate'];
      if (ult != null) {
        if (ult is! String || pathIdFromString(ult) == null) {
          throw SaveImportException(
            'invalid_ultimate_id',
            'Invalid equippedPathUltimate: $ult',
          );
        }
        if (!equippedUltimates.add(ult)) {
          throw SaveImportException(
            'duplicate_ultimate',
            'Ultimate $ult cannot be equipped in multiple sockets.',
          );
        }
        if (!masteredPaths.contains(ult)) {
          throw SaveImportException(
            'unmastered_ultimate',
            'Ultimate $ult is not mastered.',
          );
        }
        if (!isSocketUnlocked(index, highestFloor)) {
          throw SaveImportException(
            'locked_socket',
            'Socket $index is locked at highestFloor=$highestFloor.',
          );
        }
      }

      companions.add(
        DisciplineSocketsCompanion.insert(
          socketIndex: Value(index),
          equippedPathUltimate: Value(ult as String?),
        ),
      );
    }

    return companions;
  }

  static List<EquippedStrokesCompanion> _validateStrokes(List<dynamic> list) {
    if (list.length != PathId.values.length) {
      throw const SaveImportException(
        'invalid_strokes_count',
        'strokes must contain all 6 signature brush layers.',
      );
    }

    final seen = <String>{};
    final companions = <EquippedStrokesCompanion>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_stroke_entry',
          'Each stroke entry must be an object.',
        );
      }
      final strokeId = _requireString(item, 'strokeId');
      final sourcePathId = _requireString(item, 'sourcePathId');
      final expectedPath = pathIdFromStrokeId(strokeId);
      if (expectedPath == null ||
          expectedPath.id != sourcePathId ||
          !seen.add(strokeId)) {
        throw SaveImportException(
          'invalid_stroke_id',
          'Invalid strokeId/sourcePathId pair: $strokeId / $sourcePathId',
        );
      }

      companions.add(
        EquippedStrokesCompanion.insert(
          strokeId: strokeId,
          sourcePathId: sourcePathId,
          drawOrder: _requireInt(item, 'drawOrder'),
          isVisible: Value(_requireBool(item, 'isVisible')),
        ),
      );
    }

    return companions;
  }

  static Map<String, dynamic> _requireMap(
    Map<String, dynamic> parent,
    String key,
  ) {
    final val = parent[key];
    if (val is! Map<String, dynamic>) {
      throw SaveImportException('invalid_field', 'Field "$key" must be a map.');
    }
    return val;
  }

  static List<dynamic> _requireList(Map<String, dynamic> parent, String key) {
    final val = parent[key];
    if (val is! List<dynamic>) {
      throw SaveImportException(
        'invalid_field',
        'Field "$key" must be a list.',
      );
    }
    return val;
  }

  static String _requireString(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! String) {
      throw SaveImportException(
        'invalid_field',
        'Field "$key" must be a string.',
      );
    }
    return val;
  }

  static int _requireInt(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! int) {
      throw SaveImportException(
        'invalid_field',
        'Field "$key" must be an integer.',
      );
    }
    return val;
  }

  static double _requireDouble(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! num) {
      throw SaveImportException(
        'invalid_field',
        'Field "$key" must be a number.',
      );
    }
    return val.toDouble();
  }

  static bool _requireBool(Map<String, dynamic> map, String key) {
    final val = map[key];
    if (val is! bool) {
      throw SaveImportException(
        'invalid_field',
        'Field "$key" must be a boolean.',
      );
    }
    return val;
  }

  static BigNum _requireBigNum(
    Map<String, dynamic> map,
    String mantissaKey,
    String exponentKey,
  ) {
    final m = _requireDouble(map, mantissaKey);
    final e = _requireInt(map, exponentKey);
    final parsed = BigNum.tryFromParts(m, e);
    if (parsed == null) {
      throw SaveImportException(
        'invalid_bignum',
        'Invalid BigNum for ($mantissaKey, $exponentKey): ($m, $e).',
      );
    }
    return parsed;
  }
}
