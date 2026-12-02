import 'dart:convert';

import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/data/save_portability_service.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => k.toString()).toList()..sort();
    return <String, Object?>{for (final k in keys) k: _canonicalize(value[k])};
  }
  if (value is List) {
    return value.map(_canonicalize).toList(growable: false);
  }
  return value;
}

String _recomputeSignedEnvelope(Map<String, dynamic> envelope) {
  final payload = envelope['payload'] as Map<String, dynamic>;
  final canonical = jsonEncode(_canonicalize(payload));
  envelope['checksumSha256'] = sha256
      .convert(utf8.encode(canonical))
      .toString();
  return jsonEncode(envelope);
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  group('SavePortabilityService', () {
    test('exports and re-imports full database state losslessly', () async {
      await db.transaction(() async {
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            currentFloor: Value(125),
            highestFloor: Value(130),
            floorKills: Value(7),
            autoAdvance: Value(false),
            activePathId: Value('mage'),
            reduceFlash: Value(true),
          ),
        );
        await (db.update(
          db.pathMasteries,
        )..where((t) => t.pathId.equals('warrior'))).write(
          const PathMasteriesCompanion(
            currentLevel: Value(100),
            statLevel: Value(44),
            isMastered: Value(true),
            masteredAtEpochMs: Value(1764680000000),
          ),
        );
        await (db.update(
          db.inventoryMaterials,
        )..where((t) => t.materialId.equals('iron_shavings'))).write(
          const InventoryMaterialsCompanion(
            amountMantissa: Value(4.2),
            amountExponent: Value(12),
          ),
        );
        await (db.update(
          db.disciplineSockets,
        )..where((t) => t.socketIndex.equals(0))).write(
          const DisciplineSocketsCompanion(
            equippedPathUltimate: Value('warrior'),
          ),
        );
      });

      final exported = await SavePortabilityService.exportSave(db);

      // Mutate DB back to defaults before re-importing
      await (db.update(db.playerProfiles)..where((t) => t.id.equals(1))).write(
        const PlayerProfilesCompanion(
          currentFloor: Value(1),
          highestFloor: Value(1),
          floorKills: Value(0),
          autoAdvance: Value(true),
          activePathId: Value('warrior'),
          reduceFlash: Value(false),
        ),
      );

      await SavePortabilityService.importSave(db, exported);

      final profile = await db.getProfile();
      expect(profile.currentFloor, 125);
      expect(profile.highestFloor, 130);
      expect(profile.floorKills, 7);
      expect(profile.autoAdvance, isFalse);
      expect(profile.activePathId, 'mage');
      expect(profile.reduceFlash, isTrue);

      final paths = await db.getAllPaths();
      final warrior = paths.firstWhere((p) => p.pathId == 'warrior');
      expect(warrior.isMastered, isTrue);
      expect(warrior.currentLevel, 100);
      expect(warrior.statLevel, 44);

      final sockets = await db.getAllSockets();
      expect(sockets.first.equippedPathUltimate, 'warrior');
    });

    Future<void> expectImportRejected(String raw, String expectedCode) async {
      await expectLater(
        SavePortabilityService.importSave(db, raw),
        throwsA(
          isA<SaveImportException>().having(
            (e) => e.code,
            'code',
            expectedCode,
          ),
        ),
      );
    }

    test(
      'rejects oversized, malformed, unsupported schema, and bad checksum',
      () async {
        final exported = await SavePortabilityService.exportSave(db);

        await expectImportRejected('a' * (256 * 1024 + 1), 'payload_too_large');
        await expectImportRejected('{not json', 'invalid_json');

        final badSchema = jsonDecode(exported) as Map<String, dynamic>;
        badSchema['schemaVersion'] = 99;
        await expectImportRejected(jsonEncode(badSchema), 'unsupported_schema');

        final badChecksum = jsonDecode(exported) as Map<String, dynamic>;
        (badChecksum['payload']
                as Map<String, dynamic>)['profile']['currentFloor'] =
            999;
        await expectImportRejected(
          jsonEncode(badChecksum),
          'checksum_mismatch',
        );
      },
    );

    test(
      'rejects domain rule violations and leaves existing DB untouched',
      () async {
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            currentFloor: Value(15),
            highestFloor: Value(15),
          ),
        );
        final baseExport = await SavePortabilityService.exportSave(db);

        // 1. Unknown activePathId
        final badPath = jsonDecode(baseExport) as Map<String, dynamic>;
        badPath['payload']['profile']['activePathId'] = 'necromancer';
        await expectImportRejected(
          _recomputeSignedEnvelope(badPath),
          'invalid_path_id',
        );

        // 2. Unmastered Ultimate equipped
        final unmastered = jsonDecode(baseExport) as Map<String, dynamic>;
        unmastered['payload']['profile']['highestFloor'] = 100;
        unmastered['payload']['sockets'][0]['equippedPathUltimate'] = 'warrior';
        await expectImportRejected(
          _recomputeSignedEnvelope(unmastered),
          'unmastered_ultimate',
        );

        // 3. Locked socket (socket index 1 requires floor 200)
        final lockedSocket = jsonDecode(baseExport) as Map<String, dynamic>;
        lockedSocket['payload']['profile']['highestFloor'] = 150;
        final warriorEntry = (lockedSocket['payload']['paths'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .firstWhere((p) => p['pathId'] == 'warrior');
        warriorEntry['currentLevel'] = 100;
        warriorEntry['isMastered'] = true;
        lockedSocket['payload']['sockets'][1]['equippedPathUltimate'] =
            'warrior';
        await expectImportRejected(
          _recomputeSignedEnvelope(lockedSocket),
          'locked_socket',
        );

        // 4. Duplicate Ultimate across two unlocked sockets
        final dupUlt = jsonDecode(baseExport) as Map<String, dynamic>;
        dupUlt['payload']['profile']['highestFloor'] = 200;
        final dupWarrior = (dupUlt['payload']['paths'] as List<dynamic>)
            .cast<Map<String, dynamic>>()
            .firstWhere((p) => p['pathId'] == 'warrior');
        dupWarrior['currentLevel'] = 100;
        dupWarrior['isMastered'] = true;
        dupUlt['payload']['sockets'][0]['equippedPathUltimate'] = 'warrior';
        dupUlt['payload']['sockets'][1]['equippedPathUltimate'] = 'warrior';
        await expectImportRejected(
          _recomputeSignedEnvelope(dupUlt),
          'duplicate_ultimate',
        );

        // 5. Out-of-bounds BigNum
        final badBigNum = jsonDecode(baseExport) as Map<String, dynamic>;
        badBigNum['payload']['materials'][0]['amountExponent'] = 2000000;
        await expectImportRejected(
          _recomputeSignedEnvelope(badBigNum),
          'invalid_bignum',
        );

        // Confirm DB remained completely intact after all failed imports
        expect((await db.getProfile()).currentFloor, 15);
      },
    );
  });
}
