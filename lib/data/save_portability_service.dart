import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../domain/artifact.dart';
import '../domain/bignum.dart';
import '../domain/currencies.dart';
import '../domain/formulas.dart';
import '../domain/gacha.dart';
import '../domain/grand_trial.dart';
import '../domain/path_id.dart';
import '../domain/scribe_profile.dart';
import '../domain/journal.dart';
import 'journal_store.dart';
import 'app_database.dart';

class SaveImportException implements Exception {
  const SaveImportException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'SaveImportException($code): $message';
}

/// Versioned, SHA-256 checksummed JSON export/import (`specs.md §4.3`, `docs/SECURITY.md §3.4`).
///
/// Exports `schemaVersion: 3` and supports backward-compatible `schemaVersion: 1` & `2` imports.
class SavePortabilityService {
  const SavePortabilityService._();

  static const int currentSchemaVersion = 6;
  static const int maxImportBytes = 262144; // 256 KB

  /// Cleans common clipboard/paste artifacts (UTF-8 BOM, zero-width chars,
  /// smart quotes, and markdown code fences) before JSON decoding.
  static String sanitizeRawJson(String raw) {
    var cleaned = raw
        .replaceAll('\uFEFF', '')
        .replaceAll(RegExp(r'[\u200B-\u200D\u2060]'), '')
        .replaceAll('“', '"')
        .replaceAll('”', '"')
        .trim();
    if (cleaned.startsWith('```')) {
      final firstNewline = cleaned.indexOf('\n');
      if (firstNewline != -1) {
        cleaned = cleaned.substring(firstNewline + 1);
      }
      if (cleaned.endsWith('```')) {
        cleaned = cleaned.substring(0, cleaned.length - 3);
      }
      cleaned = cleaned.trim();
    }
    return cleaned;
  }

  static const Set<String> _allowedThemeModes = <String>{
    'light',
    'dark',
    'system',
  };
  static const Set<String> _allowedSpecialtyBuyModes = <String>{
    'x1',
    'x10',
    'max',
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
      final artifacts = await db.getAllArtifactRows();
      final baseStats = await db.getAllBaseStats();
      final shrines = await db.getAllShrines();
      final gachaBanners = await db.getAllGachaBanners();
      final grandTrials = await db.getAllGrandTrials();
      final scribeProfile = await db.getScribeProfile();
      final scribeTitles = await db.getAllScribeTitles();

      return <String, Object?>{
        'journal': (await JournalStore.read(db)).toJson(),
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
          'goldMantissa': profile.goldMantissa,
          'goldExponent': profile.goldExponent,
          'inkDustMantissa': profile.inkDustMantissa,
          'inkDustExponent': profile.inkDustExponent,
          'bossSeals': profile.bossSeals,
          'reforgeStones': profile.reforgeStones,
          'autoSalvageRarity': profile.autoSalvageRarity,
          'tutorialCompleted': profile.tutorialCompleted,
          'specialtyBuyMode': profile.specialtyBuyMode,
          'autoUpgradeArtifacts': profile.autoUpgradeArtifacts,
          'characterLevel': profile.characterLevel,
          'characterExpMantissa': profile.characterExpMantissa,
          'characterExpExponent': profile.characterExpExponent,
          'oracleInk': profile.oracleInk,
          'relicShards': profile.relicShards,
          'claimedPullMilestonesMask': profile.claimedPullMilestonesMask,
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
                'isUnlocked': p.isUnlocked,
                'constellationLevel': p.constellationLevel,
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
        'artifacts': artifacts
            .map(
              (a) => <String, Object?>{
                'id': a.id,
                'setPathId': a.setPathId,
                'slotId': a.slotId,
                'rarityId': a.rarityId,
                'itemFloor': a.itemFloor,
                'enhanceLevel': a.enhanceLevel,
                'isLocked': a.isLocked,
                'equippedSlotId': a.equippedSlotId,
                'mainStatType': a.mainStatType,
                'mainStatValue': a.mainStatValue,
                'substatsJson': a.substatsJson,
                'uniqueEffectId': a.uniqueEffectId,
              },
            )
            .toList(growable: false),
        'baseStats': baseStats
            .map((b) => <String, Object?>{'statId': b.statId, 'level': b.level})
            .toList(growable: false),
        'shrines': shrines
            .map(
              (sh) => <String, Object?>{
                'shrineId': sh.shrineId,
                'level': sh.level,
              },
            )
            .toList(growable: false),
        'gachaBanners': gachaBanners
            .map(
              (g) => <String, Object?>{
                'bannerId': g.bannerId,
                'pityCount': g.pityCount,
                'totalPulls': g.totalPulls,
                'guaranteedFeatured': g.guaranteedFeatured,
              },
            )
            .toList(growable: false),
        'grandTrials': grandTrials
            .map(
              (t) => <String, Object?>{
                'trialId': t.trialId,
                'displayName': t.displayName,
                'highestTierCleared': t.highestTierCleared,
                'bestDamageMantissa': t.bestDamageMantissa,
                'bestDamageExponent': t.bestDamageExponent,
                'fastestClearSeconds': t.fastestClearSeconds,
                'firstClearedAtEpochMs': t.firstClearedAt
                    ?.toUtc()
                    .millisecondsSinceEpoch,
              },
            )
            .toList(growable: false),
        'scribeProfile': <String, Object?>{
          'username': scribeProfile.username,
          'activeTitle': scribeProfile.activeTitle,
          'hankoRadical': scribeProfile.hankoRadical,
          'peakDpsMantissa': scribeProfile.peakDpsMantissa,
          'peakDpsExponent': scribeProfile.peakDpsExponent,
        },
        'scribeTitles': scribeTitles
            .map(
              (st) => <String, Object?>{
                'titleKey': st.titleKey,
                'displayTitle': st.displayTitle,
                'isUnlocked': st.isUnlocked,
                'unlockedAtEpochMs': st.unlockedAt
                    ?.toUtc()
                    .millisecondsSinceEpoch,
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

  static Future<void> _ensureRecoveryTable(AppDatabase db) =>
      db.customStatement(
        'CREATE TABLE IF NOT EXISTS local_recovery (id INTEGER PRIMARY KEY, snapshot TEXT NOT NULL)',
      );

  static Future<List<String>> recoverySaves(AppDatabase db) async {
    await _ensureRecoveryTable(db);
    final rows = await db
        .customSelect('SELECT snapshot FROM local_recovery ORDER BY id DESC')
        .get();
    return rows.map((row) => row.read<String>('snapshot')).toList();
  }

  /// Validates [rawJson] completely before opening a database write transaction.
  static Future<void> importSave(
    AppDatabase db,
    String rawJson, {
    bool keepBackup = false,
  }) async {
    final sanitized = sanitizeRawJson(rawJson);
    if (sanitized.isEmpty) {
      throw const SaveImportException(
        'empty_input',
        'No JSON save data was pasted.',
      );
    }
    if (utf8.encode(sanitized).length > maxImportBytes) {
      throw const SaveImportException(
        'payload_too_large',
        'Save payload exceeds 256 KB limit.',
      );
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(sanitized);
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
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > currentSchemaVersion) {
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

    final Journal journal;
    try {
      journal = Journal.fromJson(payload['journal']);
    } on FormatException {
      throw const SaveImportException(
        'invalid_journal',
        'Invalid journal or build preset.',
      );
    }
    final profileMap = _requireMap(payload, 'profile');
    final pathsList = _requireList(payload, 'paths');
    final materialsList = _requireList(payload, 'materials');
    final socketsList = _requireList(payload, 'sockets');
    final strokesList = _requireList(payload, 'strokes');

    final pathResult = _validatePaths(pathsList, schemaVersion: schemaVersion);
    final profileCompanion = _validateProfile(
      profileMap,
      schemaVersion: schemaVersion,
      legacyCharacterLevel: 1 + pathResult.totalLegacyLevelUps,
    );
    final highestFloor = profileCompanion.highestFloor.value;

    final materialCompanions = _validateMaterials(
      materialsList,
      schemaVersion: schemaVersion,
    );
    final socketCompanions = _validateSockets(
      socketsList,
      masteredPaths: pathResult.masteredPaths,
      highestFloor: highestFloor,
    );
    final strokeCompanions = _validateStrokes(
      strokesList,
      schemaVersion: schemaVersion,
    );

    final artifactCompanions = schemaVersion >= 2
        ? _validateArtifacts(_requireList(payload, 'artifacts'))
        : const <ArtifactItemsCompanion>[];
    final baseStatCompanions = schemaVersion >= 2
        ? _validateBaseStats(_requireList(payload, 'baseStats'))
        : <BaseStatUpgradesCompanion>[
            for (final stat in BaseStatType.values)
              BaseStatUpgradesCompanion.insert(statId: stat.id),
          ];
    final shrineCompanions = schemaVersion >= 2
        ? _validateShrines(_requireList(payload, 'shrines'))
        : <BossShrineUpgradesCompanion>[
            for (final shrine in ShrineType.values)
              BossShrineUpgradesCompanion.insert(shrineId: shrine.id),
          ];
    final gachaCompanions = schemaVersion >= 5
        ? _validateGachaBanners(_requireList(payload, 'gachaBanners'))
        : <GachaBannerStatesCompanion>[
            for (final banner in GachaBannerId.values)
              GachaBannerStatesCompanion.insert(bannerId: banner.id),
          ];
    final grandTrialCompanions = schemaVersion >= 6
        ? _validateGrandTrials(_requireList(payload, 'grandTrials'))
        : <GrandTrialsCompanion>[
            for (final trial in GrandTrialId.values)
              GrandTrialsCompanion.insert(
                trialId: trial.id,
                displayName: trial.displayName,
              ),
          ];
    final scribeProfileCompanion = schemaVersion >= 6
        ? _validateScribeProfile(_requireMap(payload, 'scribeProfile'))
        : const ScribeProfilesCompanion(id: Value(1));
    final scribeTitleCompanions = schemaVersion >= 6
        ? _validateScribeTitles(_requireList(payload, 'scribeTitles'))
        : <ScribeMilestoneTitlesCompanion>[
            for (final spec in kScribeTitleCatalog)
              ScribeMilestoneTitlesCompanion.insert(
                titleKey: spec.titleKey,
                displayTitle: spec.displayTitle,
                isUnlocked: Value(spec.unlockedByDefault),
              ),
          ];

    await db.transaction(() async {
      if (keepBackup) {
        final snapshot = await exportSave(db);
        if (utf8.encode(snapshot).length > maxImportBytes) {
          throw const SaveImportException(
            'backup_size',
            'Current save exceeds the recovery limit.',
          );
        }
        await _ensureRecoveryTable(db);
        await db.customStatement(
          'INSERT INTO local_recovery (snapshot) VALUES (?)',
          [snapshot],
        );
        await db.customStatement(
          'DELETE FROM local_recovery WHERE id NOT IN (SELECT id FROM local_recovery ORDER BY id DESC LIMIT 3)',
        );
      }
      await JournalStore.write(db, journal);
      await db.delete(db.disciplineSockets).go();
      await db.delete(db.equippedStrokes).go();
      await db.delete(db.inventoryMaterials).go();
      await db.delete(db.pathMasteries).go();
      await db.delete(db.artifactItems).go();
      await db.delete(db.baseStatUpgrades).go();
      await db.delete(db.bossShrineUpgrades).go();
      await db.delete(db.gachaBannerStates).go();
      await db.delete(db.grandTrials).go();
      await db.delete(db.scribeProfiles).go();
      await db.delete(db.scribeMilestoneTitles).go();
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
      for (final a in artifactCompanions) {
        await db.into(db.artifactItems).insert(a);
      }
      for (final b in baseStatCompanions) {
        await db.into(db.baseStatUpgrades).insert(b);
      }
      for (final sh in shrineCompanions) {
        await db.into(db.bossShrineUpgrades).insert(sh);
      }
      for (final g in gachaCompanions) {
        await db.into(db.gachaBannerStates).insert(g);
      }
      for (final gt in grandTrialCompanions) {
        await db.into(db.grandTrials).insert(gt);
      }
      await db.into(db.scribeProfiles).insert(scribeProfileCompanion);
      for (final st in scribeTitleCompanions) {
        await db.into(db.scribeMilestoneTitles).insert(st);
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

  static PlayerProfilesCompanion _validateProfile(
    Map<String, dynamic> map, {
    required int schemaVersion,
    int legacyCharacterLevel = 1,
  }) {
    final isV2 = schemaVersion >= 2;
    final isV3 = schemaVersion >= 3;
    final isV4 = schemaVersion >= 4;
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

    final gold = isV2
        ? _requireBigNum(map, 'goldMantissa', 'goldExponent')
        : BigNum.zero;
    final inkDust = isV2
        ? _requireBigNum(map, 'inkDustMantissa', 'inkDustExponent')
        : BigNum.zero;
    final bossSeals = isV2 ? _requireInt(map, 'bossSeals') : 0;
    final reforgeStones = isV2 ? _requireInt(map, 'reforgeStones') : 0;
    final autoSalvageRarity = isV2 ? _requireInt(map, 'autoSalvageRarity') : -1;
    final tutorialCompleted = isV2
        ? _requireBool(map, 'tutorialCompleted')
        : false;
    final specialtyBuyMode = isV3 || map.containsKey('specialtyBuyMode')
        ? _requireString(map, 'specialtyBuyMode')
        : 'x1';
    if (!_allowedSpecialtyBuyModes.contains(specialtyBuyMode)) {
      throw SaveImportException(
        'invalid_specialty_buy_mode',
        'Unsupported specialtyBuyMode: $specialtyBuyMode',
      );
    }
    final autoUpgradeArtifacts = isV3 || map.containsKey('autoUpgradeArtifacts')
        ? _requireBool(map, 'autoUpgradeArtifacts')
        : false;
    final characterLevel = isV4 || map.containsKey('characterLevel')
        ? _requireInt(map, 'characterLevel')
        : legacyCharacterLevel;
    if (characterLevel < 1) {
      throw const SaveImportException(
        'invalid_character_level',
        'characterLevel must be >= 1.',
      );
    }
    final characterExp = isV4 || map.containsKey('characterExpMantissa')
        ? _requireBigNum(map, 'characterExpMantissa', 'characterExpExponent')
        : BigNum.zero;
    final oracleInk = schemaVersion >= 5 ? _requireInt(map, 'oracleInk') : 0;
    final relicShards = schemaVersion >= 5
        ? _requireInt(map, 'relicShards')
        : 0;
    final claimedPullMilestonesMask = schemaVersion >= 5
        ? _requireInt(map, 'claimedPullMilestonesMask')
        : 0;

    if (bossSeals < 0 ||
        reforgeStones < 0 ||
        oracleInk < 0 ||
        relicShards < 0 ||
        claimedPullMilestonesMask < 0) {
      throw const SaveImportException(
        'invalid_currency',
        'Currencies and milestone masks must be >= 0.',
      );
    }
    if (autoSalvageRarity < -1 || autoSalvageRarity > 9) {
      throw const SaveImportException(
        'invalid_auto_salvage',
        'autoSalvageRarity must be in -1..9.',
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
      goldMantissa: Value(gold.mantissa),
      goldExponent: Value(gold.exponent),
      inkDustMantissa: Value(inkDust.mantissa),
      inkDustExponent: Value(inkDust.exponent),
      bossSeals: Value(bossSeals),
      reforgeStones: Value(reforgeStones),
      autoSalvageRarity: Value(autoSalvageRarity),
      tutorialCompleted: Value(tutorialCompleted),
      specialtyBuyMode: Value(specialtyBuyMode),
      autoUpgradeArtifacts: Value(autoUpgradeArtifacts),
      characterLevel: Value(characterLevel),
      characterExpMantissa: Value(characterExp.mantissa),
      characterExpExponent: Value(characterExp.exponent),
      oracleInk: Value(oracleInk),
      relicShards: Value(relicShards),
      claimedPullMilestonesMask: Value(claimedPullMilestonesMask),
    );
  }

  static ({
    List<PathMasteriesCompanion> companions,
    Set<String> masteredPaths,
    int totalLegacyLevelUps,
  })
  _validatePaths(List<dynamic> list, {required int schemaVersion}) {
    final expectedCount = schemaVersion >= 5
        ? PathId.values.length
        : (schemaVersion == 4 ? 12 : 6);
    if (list.length != expectedCount) {
      throw SaveImportException(
        'invalid_paths_count',
        'paths must contain all $expectedCount Paths for schema v$schemaVersion.',
      );
    }

    final seen = <String>{};
    final mastered = <String>{};
    final companions = <PathMasteriesCompanion>[];
    var totalLegacyUps = 0;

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
      totalLegacyUps += currentLevel - 1;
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

      final parsedPath = pathIdFromString(pathId)!;
      final isUnlocked = schemaVersion >= 5
          ? _requireBool(item, 'isUnlocked')
          : !parsedPath.isMythic;
      final constellationLevel = schemaVersion >= 5
          ? _requireInt(item, 'constellationLevel')
          : 0;
      if (constellationLevel < 0 ||
          constellationLevel > kMaxConstellationLevel) {
        throw SaveImportException(
          'invalid_constellation',
          'constellationLevel out of bounds: $constellationLevel',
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
          isUnlocked: Value(isUnlocked),
          constellationLevel: Value(constellationLevel),
        ),
      );
    }

    for (final path in PathId.values) {
      if (!seen.contains(path.id)) {
        companions.add(
          PathMasteriesCompanion.insert(
            pathId: path.id,
            isUnlocked: Value(!path.isMythic),
          ),
        );
      }
    }

    return (
      companions: companions,
      masteredPaths: mastered,
      totalLegacyLevelUps: totalLegacyUps,
    );
  }

  static List<InventoryMaterialsCompanion> _validateMaterials(
    List<dynamic> list, {
    required int schemaVersion,
  }) {
    final expectedCount = schemaVersion >= 5
        ? PathId.values.length
        : (schemaVersion == 4 ? 12 : 6);
    if (list.length != expectedCount) {
      throw SaveImportException(
        'invalid_materials_count',
        'materials must contain all $expectedCount Path materials.',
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

    for (final path in PathId.values) {
      if (!seen.contains(path.materialId)) {
        companions.add(
          InventoryMaterialsCompanion.insert(materialId: path.materialId),
        );
      }
    }

    return companions;
  }

  static List<DisciplineSocketsCompanion> _validateSockets(
    List<dynamic> list, {
    required Set<String> masteredPaths,
    required int highestFloor,
  }) {
    if (list.isEmpty || list.length > kDisciplineSocketCount) {
      throw SaveImportException(
        'invalid_sockets_count',
        'sockets must contain between 1 and $kDisciplineSocketCount socket entries.',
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
          index >= kDisciplineSocketCount ||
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
        if (!isSocketUnlocked(index, masteredPaths.length)) {
          throw SaveImportException(
            'locked_socket',
            'Socket $index is locked (requires ${index + 1} mastered classes, have ${masteredPaths.length}).',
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

    for (var i = 0; i < kDisciplineSocketCount; i++) {
      if (!seenIndices.contains(i)) {
        companions.add(
          DisciplineSocketsCompanion.insert(
            socketIndex: Value(i),
            equippedPathUltimate: const Value(null),
          ),
        );
      }
    }

    return companions;
  }

  static List<EquippedStrokesCompanion> _validateStrokes(
    List<dynamic> list, {
    required int schemaVersion,
  }) {
    final expectedCount = schemaVersion >= 5
        ? PathId.values.length
        : (schemaVersion == 4 ? 12 : 6);
    if (list.length != expectedCount) {
      throw SaveImportException(
        'invalid_strokes_count',
        'strokes must contain all $expectedCount signature brush layers.',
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

    for (final path in PathId.values) {
      if (!seen.contains(path.strokeId)) {
        companions.add(
          EquippedStrokesCompanion.insert(
            strokeId: path.strokeId,
            sourcePathId: path.id,
            drawOrder: path.defaultDrawOrder,
          ),
        );
      }
    }

    return companions;
  }

  static List<ArtifactItemsCompanion> _validateArtifacts(List<dynamic> list) {
    if (list.length >
        (kMaxArtifactBagCapacity + ArtifactSlot.values.length) *
            PathId.values.length) {
      throw const SaveImportException(
        'invalid_artifact_count',
        'Artifact count exceeds maximum allowed capacity.',
      );
    }

    final seenIds = <String>{};
    final seenEquippedSlots = <String>{};
    final companions = <ArtifactItemsCompanion>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_artifact_entry',
          'Each artifact entry must be an object.',
        );
      }
      final id = _requireString(item, 'id');
      if (id.isEmpty || !seenIds.add(id)) {
        throw SaveImportException(
          'invalid_artifact_id',
          'Bad artifact id: $id',
        );
      }
      final setPathId = _requireString(item, 'setPathId');
      if (pathIdFromString(setPathId) == null) {
        throw SaveImportException(
          'invalid_path_id',
          'Bad setPathId: $setPathId',
        );
      }
      final slotId = _requireString(item, 'slotId');
      if (artifactSlotFromString(slotId) == null) {
        throw SaveImportException('invalid_slot_id', 'Bad slotId: $slotId');
      }
      final rarityId = _requireString(item, 'rarityId');
      if (artifactRarityFromString(rarityId) == null) {
        throw SaveImportException(
          'invalid_rarity_id',
          'Bad rarityId: $rarityId',
        );
      }
      final itemFloor = _requireInt(item, 'itemFloor');
      final enhanceLevel = _requireInt(item, 'enhanceLevel');
      if (itemFloor < 1 ||
          enhanceLevel < 0 ||
          enhanceLevel > kMaxArtifactEnhanceLevel) {
        throw const SaveImportException(
          'invalid_artifact_bounds',
          'Artifact floor/enhanceLevel out of bounds.',
        );
      }
      final isLocked = _requireBool(item, 'isLocked');
      final equippedSlotId = item['equippedSlotId'];
      if (equippedSlotId != null) {
        if (equippedSlotId is! String ||
            equippedSlotId != slotId ||
            !seenEquippedSlots.add('$setPathId:$equippedSlotId')) {
          throw SaveImportException(
            'invalid_equipped_slot',
            'Invalid or duplicate equippedSlotId: $equippedSlotId',
          );
        }
      }
      final mainStatType = _requireString(item, 'mainStatType');
      if (artifactStatTypeFromString(mainStatType) == null) {
        throw SaveImportException(
          'invalid_stat_type',
          'Bad mainStatType: $mainStatType',
        );
      }
      final mainStatValue = _requireDouble(item, 'mainStatValue');
      if (!mainStatValue.isFinite || mainStatValue < 0.0) {
        throw const SaveImportException(
          'invalid_stat_value',
          'mainStatValue must be finite and >= 0.',
        );
      }
      final substatsJson = _requireString(item, 'substatsJson');
      try {
        final decodedSubs = jsonDecode(substatsJson);
        if (decodedSubs is! List) {
          throw const SaveImportException(
            'invalid_substats',
            'substatsJson must encode a list.',
          );
        }
      } on FormatException catch (_) {
        throw const SaveImportException(
          'invalid_substats',
          'substatsJson is not valid JSON.',
        );
      }
      final uniqueEffectId = item['uniqueEffectId'];
      if (uniqueEffectId != null &&
          (uniqueEffectId is! String ||
              uniqueEffectIdFromString(uniqueEffectId) == null)) {
        throw SaveImportException(
          'invalid_unique_effect',
          'Bad uniqueEffectId: $uniqueEffectId',
        );
      }

      companions.add(
        ArtifactItemsCompanion.insert(
          id: id,
          setPathId: setPathId,
          slotId: slotId,
          rarityId: rarityId,
          itemFloor: itemFloor,
          enhanceLevel: Value(enhanceLevel),
          isLocked: Value(isLocked),
          equippedSlotId: Value(equippedSlotId as String?),
          mainStatType: mainStatType,
          mainStatValue: mainStatValue,
          substatsJson: substatsJson,
          uniqueEffectId: Value(uniqueEffectId as String?),
        ),
      );
    }

    return companions;
  }

  static List<BaseStatUpgradesCompanion> _validateBaseStats(
    List<dynamic> list,
  ) {
    if (list.length != BaseStatType.values.length) {
      throw const SaveImportException(
        'invalid_base_stats_count',
        'baseStats must contain all 5 entries.',
      );
    }
    final seen = <String>{};
    final companions = <BaseStatUpgradesCompanion>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_base_stat_entry',
          'Each baseStat entry must be an object.',
        );
      }
      final statId = _requireString(item, 'statId');
      final parsed = baseStatTypeFromString(statId);
      if (parsed == null || !seen.add(statId)) {
        throw SaveImportException('invalid_stat_id', 'Bad statId: $statId');
      }
      final level = _requireInt(item, 'level');
      final cap = parsed.maxLevel;
      if (level < 0 || (cap != null && level > cap)) {
        throw SaveImportException(
          'invalid_base_stat_level',
          'BaseStat $statId level out of bounds: $level',
        );
      }
      companions.add(
        BaseStatUpgradesCompanion.insert(statId: statId, level: Value(level)),
      );
    }
    return companions;
  }

  static List<BossShrineUpgradesCompanion> _validateShrines(
    List<dynamic> list,
  ) {
    final seen = <String>{};
    final companions = <BossShrineUpgradesCompanion>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_shrine_entry',
          'Each shrine entry must be an object.',
        );
      }
      final shrineId = _requireString(item, 'shrineId');
      final parsed = shrineTypeFromString(shrineId);
      if (parsed == null || !seen.add(shrineId)) {
        throw SaveImportException(
          'invalid_shrine_id',
          'Bad shrineId: $shrineId',
        );
      }
      final level = _requireInt(item, 'level');
      if (level < 0 || level > parsed.maxLevel) {
        throw SaveImportException(
          'invalid_shrine_level',
          'Shrine $shrineId level out of bounds: $level',
        );
      }
      companions.add(
        BossShrineUpgradesCompanion.insert(
          shrineId: shrineId,
          level: Value(level),
        ),
      );
    }
    for (final shrine in ShrineType.values) {
      if (!seen.contains(shrine.id)) {
        companions.add(
          BossShrineUpgradesCompanion.insert(
            shrineId: shrine.id,
            level: const Value(0),
          ),
        );
      }
    }
    return companions;
  }

  static List<GachaBannerStatesCompanion> _validateGachaBanners(
    List<dynamic> list,
  ) {
    final seen = <String>{};
    final companions = <GachaBannerStatesCompanion>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_gacha_entry',
          'Each gachaBanner entry must be an object.',
        );
      }
      final bannerId = _requireString(item, 'bannerId');
      final parsed = gachaBannerIdFromString(bannerId);
      if (parsed == null || !seen.add(bannerId)) {
        throw SaveImportException(
          'invalid_gacha_banner',
          'Invalid or duplicate bannerId: $bannerId',
        );
      }
      final pityCount = _requireInt(item, 'pityCount');
      final totalPulls = _requireInt(item, 'totalPulls');
      final guaranteedFeatured = _requireBool(item, 'guaranteedFeatured');
      if (pityCount < 0 || pityCount > kGachaHardPity || totalPulls < 0) {
        throw SaveImportException(
          'invalid_gacha_pity',
          'Gacha banner $bannerId pity/pulls out of bounds.',
        );
      }
      companions.add(
        GachaBannerStatesCompanion.insert(
          bannerId: bannerId,
          pityCount: Value(pityCount),
          totalPulls: Value(totalPulls),
          guaranteedFeatured: Value(guaranteedFeatured),
        ),
      );
    }
    for (final banner in GachaBannerId.values) {
      if (!seen.contains(banner.id)) {
        companions.add(GachaBannerStatesCompanion.insert(bannerId: banner.id));
      }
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

  static List<GrandTrialsCompanion> _validateGrandTrials(List<dynamic> list) {
    final byId = <GrandTrialId, GrandTrialsCompanion>{};
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_grand_trials',
          'Each grandTrials entry must be an object.',
        );
      }
      final trialIdStr = _requireString(raw, 'trialId');
      final trialId = grandTrialIdFromString(trialIdStr);
      if (trialId == null) {
        throw SaveImportException(
          'invalid_grand_trials',
          'Unknown trialId "$trialIdStr".',
        );
      }
      final tier = _requireInt(raw, 'highestTierCleared');
      if (tier < 0 || tier > kGrandTrialBrackets.length) {
        throw SaveImportException(
          'invalid_grand_trials',
          'Invalid highestTierCleared $tier for ${trialId.id}.',
        );
      }
      final bestDmg = _requireBigNum(
        raw,
        'bestDamageMantissa',
        'bestDamageExponent',
      );
      final fastest = raw['fastestClearSeconds'];
      if (fastest != null && fastest is! num) {
        throw const SaveImportException(
          'invalid_grand_trials',
          'fastestClearSeconds must be a number or null.',
        );
      }
      final firstClearedMs = raw['firstClearedAtEpochMs'];
      if (firstClearedMs != null && firstClearedMs is! int) {
        throw const SaveImportException(
          'invalid_grand_trials',
          'firstClearedAtEpochMs must be an integer or null.',
        );
      }
      byId[trialId] = GrandTrialsCompanion.insert(
        trialId: trialId.id,
        displayName: trialId.displayName,
        highestTierCleared: Value(tier),
        bestDamageMantissa: Value(bestDmg.mantissa),
        bestDamageExponent: Value(bestDmg.exponent),
        fastestClearSeconds: Value(fastest?.toDouble()),
        firstClearedAt: Value(
          firstClearedMs != null
              ? DateTime.fromMillisecondsSinceEpoch(firstClearedMs, isUtc: true)
              : null,
        ),
      );
    }
    return <GrandTrialsCompanion>[
      for (final trial in GrandTrialId.values)
        byId[trial] ??
            GrandTrialsCompanion.insert(
              trialId: trial.id,
              displayName: trial.displayName,
            ),
    ];
  }

  static ScribeProfilesCompanion _validateScribeProfile(
    Map<String, dynamic> map,
  ) {
    final username = sanitizeScribeUsername(_requireString(map, 'username'));
    final activeTitle = _requireString(map, 'activeTitle').trim();
    final hanko = sanitizeHankoRadical(_requireString(map, 'hankoRadical'));
    final peakDps = _requireBigNum(map, 'peakDpsMantissa', 'peakDpsExponent');
    return ScribeProfilesCompanion(
      id: const Value(1),
      username: Value(username),
      activeTitle: Value(activeTitle.isEmpty ? 'The Spotless' : activeTitle),
      hankoRadical: Value(hanko),
      peakDpsMantissa: Value(peakDps.mantissa),
      peakDpsExponent: Value(peakDps.exponent),
    );
  }

  static List<ScribeMilestoneTitlesCompanion> _validateScribeTitles(
    List<dynamic> list,
  ) {
    final byKey = <String, ScribeMilestoneTitlesCompanion>{};
    for (final raw in list) {
      if (raw is! Map<String, dynamic>) {
        throw const SaveImportException(
          'invalid_scribe_titles',
          'Each scribeTitles entry must be an object.',
        );
      }
      final key = _requireString(raw, 'titleKey');
      final display = _requireString(raw, 'displayTitle');
      final isUnlocked = _requireBool(raw, 'isUnlocked');
      final unlockedMs = raw['unlockedAtEpochMs'];
      if (unlockedMs != null && unlockedMs is! int) {
        throw const SaveImportException(
          'invalid_scribe_titles',
          'unlockedAtEpochMs must be an integer or null.',
        );
      }
      byKey[key] = ScribeMilestoneTitlesCompanion.insert(
        titleKey: key,
        displayTitle: display,
        isUnlocked: Value(isUnlocked),
        unlockedAt: Value(
          unlockedMs != null
              ? DateTime.fromMillisecondsSinceEpoch(unlockedMs, isUtc: true)
              : null,
        ),
      );
    }
    return <ScribeMilestoneTitlesCompanion>[
      for (final spec in kScribeTitleCatalog)
        byKey[spec.titleKey] ??
            ScribeMilestoneTitlesCompanion.insert(
              titleKey: spec.titleKey,
              displayTitle: spec.displayTitle,
              isUnlocked: Value(spec.unlockedByDefault),
            ),
    ];
  }
}
