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

  test(
    'recovery retains three valid pre-import snapshots newest first',
    () async {
      final initial = await SavePortabilityService.exportSave(db);
      for (var floor = 2; floor <= 5; floor++) {
        await db
            .update(db.playerProfiles)
            .write(
              PlayerProfilesCompanion(
                currentFloor: Value(floor),
                highestFloor: Value(floor),
              ),
            );
        await SavePortabilityService.importSave(db, initial, keepBackup: true);
      }
      final saves = await SavePortabilityService.recoverySaves(db);
      expect(saves, hasLength(3));
      for (var i = 0; i < 3; i++) {
        await SavePortabilityService.importSave(db, saves[i]);
        expect(
          (await db.select(db.playerProfiles).getSingle()).currentFloor,
          5 - i,
        );
      }
    },
  );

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
            goldMantissa: Value(1.5),
            goldExponent: Value(4),
            bossSeals: Value(7),
            reforgeStones: Value(2),
            autoSalvageRarity: Value(3),
            tutorialCompleted: Value(true),
            specialtyBuyMode: Value('max'),
            autoUpgradeArtifacts: Value(true),
          ),
        );
        await (db.update(db.baseStatUpgrades)
              ..where((t) => t.statId.equals('strike')))
            .write(const BaseStatUpgradesCompanion(level: Value(5)));
        await (db.update(db.bossShrineUpgrades)
              ..where((t) => t.shrineId.equals('boss_timer')))
            .write(const BossShrineUpgradesCompanion(level: Value(3)));
        await db
            .into(db.artifactItems)
            .insert(
              ArtifactItemsCompanion.insert(
                id: 'art_export_test',
                setPathId: 'warrior',
                slotId: 'weapon',
                rarityId: 'white',
                itemFloor: 260,
                enhanceLevel: const Value(4),
                isLocked: const Value(true),
                equippedSlotId: const Value('weapon'),
                mainStatType: 'flat_strike',
                mainStatValue: 120.0,
                substatsJson: '[{"type":"strike_percent","value":12.0}]',
                uniqueEffectId: const Value('prismatic_surge'),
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
      final decodedExport = jsonDecode(exported) as Map<String, dynamic>;
      expect(
        decodedExport['schemaVersion'],
        SavePortabilityService.currentSchemaVersion,
      );
      expect(decodedExport['payload']['profile']['specialtyBuyMode'], 'max');
      expect(decodedExport['payload']['profile']['autoUpgradeArtifacts'], true);

      // Mutate DB back to defaults before re-importing
      await (db.update(db.playerProfiles)..where((t) => t.id.equals(1))).write(
        const PlayerProfilesCompanion(
          currentFloor: Value(1),
          highestFloor: Value(1),
          floorKills: Value(0),
          autoAdvance: Value(true),
          activePathId: Value('warrior'),
          reduceFlash: Value(false),
          specialtyBuyMode: Value('x1'),
          autoUpgradeArtifacts: Value(false),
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
      expect(profile.specialtyBuyMode, 'max');
      expect(profile.autoUpgradeArtifacts, isTrue);

      final paths = await db.getAllPaths();
      final warrior = paths.firstWhere((p) => p.pathId == 'warrior');
      expect(warrior.isMastered, isTrue);
      expect(warrior.currentLevel, 100);
      expect(warrior.statLevel, 44);

      final sockets = await db.getAllSockets();
      expect(sockets.first.equippedPathUltimate, 'warrior');

      expect(profile.goldMantissa, 1.5);
      expect(profile.goldExponent, 4);
      expect(profile.bossSeals, 7);
      expect(profile.reforgeStones, 2);
      expect(profile.autoSalvageRarity, 3);
      expect(profile.tutorialCompleted, isTrue);

      final artifacts = await db.getAllArtifactRows();
      expect(artifacts, hasLength(1));
      expect(artifacts.first.rarityId, 'white');
      expect(artifacts.first.uniqueEffectId, 'prismatic_surge');

      final baseStats = await db.getAllBaseStats();
      expect(baseStats.firstWhere((b) => b.statId == 'strike').level, 5);
    });

    test('accepts backward-compatible v1 JSON saves cleanly', () async {
      const legacy6 = <String>{
        'warrior',
        'mage',
        'rogue',
        'scribe',
        'cook',
        'blacksmith',
      };
      const legacyMats = <String>{
        'iron_shavings',
        'lampblack_soot',
        'graphite_dust',
        'oak_gall_ink',
        'coarse_salt',
        'coal_cinders',
      };
      final exportedV4 = jsonDecode(
        await SavePortabilityService.exportSave(db),
      ) as Map<String, dynamic>;
      final payload = exportedV4['payload'] as Map<String, dynamic>;
      payload['paths'] = (payload['paths'] as List<dynamic>)
          .where((p) => legacy6.contains((p as Map<String, dynamic>)['pathId']))
          .toList();
      payload['materials'] = (payload['materials'] as List<dynamic>)
          .where(
            (m) =>
                legacyMats.contains((m as Map<String, dynamic>)['materialId']),
          )
          .toList();
      payload['strokes'] = (payload['strokes'] as List<dynamic>)
          .where(
            (s) =>
                legacy6.contains((s as Map<String, dynamic>)['sourcePathId']),
          )
          .toList();
      payload.remove('artifacts');
      payload.remove('baseStats');
      payload.remove('shrines');
      final prof = payload['profile'] as Map<String, dynamic>;
      prof['currentFloor'] = 33;
      prof['highestFloor'] = 33;
      for (final k in [
        'goldMantissa',
        'goldExponent',
        'inkDustMantissa',
        'inkDustExponent',
        'bossSeals',
        'reforgeStones',
        'autoSalvageRarity',
        'tutorialCompleted',
        'specialtyBuyMode',
        'autoUpgradeArtifacts',
        'characterLevel',
        'characterExpMantissa',
        'characterExpExponent',
      ]) {
        prof.remove(k);
      }
      exportedV4['schemaVersion'] = 1;

      await SavePortabilityService.importSave(
        db,
        _recomputeSignedEnvelope(exportedV4),
      );
      final imported = await db.getProfile();
      expect(imported.currentFloor, 33);
      expect(imported.bossSeals, 0);
      expect(imported.specialtyBuyMode, 'x1');
      expect(imported.autoUpgradeArtifacts, isFalse);
      expect((await db.getAllBaseStats()).length, 5);
      expect((await db.getAllShrines()).length, 9);
    });

    test('accepts backward-compatible v2 JSON saves cleanly', () async {
      const legacy6 = <String>{
        'warrior',
        'mage',
        'rogue',
        'scribe',
        'cook',
        'blacksmith',
      };
      const legacyMats = <String>{
        'iron_shavings',
        'lampblack_soot',
        'graphite_dust',
        'oak_gall_ink',
        'coarse_salt',
        'coal_cinders',
      };
      final exportedV4 = jsonDecode(
        await SavePortabilityService.exportSave(db),
      ) as Map<String, dynamic>;
      final payload = exportedV4['payload'] as Map<String, dynamic>;
      payload['paths'] = (payload['paths'] as List<dynamic>)
          .where((p) => legacy6.contains((p as Map<String, dynamic>)['pathId']))
          .toList();
      payload['materials'] = (payload['materials'] as List<dynamic>)
          .where(
            (m) =>
                legacyMats.contains((m as Map<String, dynamic>)['materialId']),
          )
          .toList();
      payload['strokes'] = (payload['strokes'] as List<dynamic>)
          .where(
            (s) =>
                legacy6.contains((s as Map<String, dynamic>)['sourcePathId']),
          )
          .toList();
      final prof = payload['profile'] as Map<String, dynamic>;
      prof['currentFloor'] = 44;
      prof['highestFloor'] = 50;
      prof['bossSeals'] = 5;
      prof.remove('specialtyBuyMode');
      prof.remove('autoUpgradeArtifacts');
      prof.remove('characterLevel');
      prof.remove('characterExpMantissa');
      prof.remove('characterExpExponent');
      exportedV4['schemaVersion'] = 2;

      await SavePortabilityService.importSave(
        db,
        _recomputeSignedEnvelope(exportedV4),
      );
      final imported = await db.getProfile();
      expect(imported.currentFloor, 44);
      expect(imported.highestFloor, 50);
      expect(imported.bossSeals, 5);
      expect(imported.specialtyBuyMode, 'x1');
      expect(imported.autoUpgradeArtifacts, isFalse);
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

        // 3. Locked socket (socket index 1 requires floor 20)
        final lockedSocket = jsonDecode(baseExport) as Map<String, dynamic>;
        lockedSocket['payload']['profile']['highestFloor'] = 15;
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

        // 6. Invalid specialtyBuyMode
        final badBuyMode = jsonDecode(baseExport) as Map<String, dynamic>;
        badBuyMode['payload']['profile']['specialtyBuyMode'] = 'x100';
        await expectImportRejected(
          _recomputeSignedEnvelope(badBuyMode),
          'invalid_specialty_buy_mode',
        );

        // 7. Non-boolean autoUpgradeArtifacts
        final badAutoUpgrade = jsonDecode(baseExport) as Map<String, dynamic>;
        badAutoUpgrade['payload']['profile']['autoUpgradeArtifacts'] = 'yes';
        await expectImportRejected(
          _recomputeSignedEnvelope(badAutoUpgrade),
          'invalid_field',
        );

        // 8. Duplicate equipped (setPathId, equippedSlotId) for same class
        final dupEquipped = jsonDecode(baseExport) as Map<String, dynamic>;
        dupEquipped['payload']['artifacts'] = <Map<String, Object?>>[
          <String, Object?>{
            'id': 'art_dup_1',
            'setPathId': 'warrior',
            'slotId': 'weapon',
            'rarityId': 'red',
            'itemFloor': 10,
            'enhanceLevel': 0,
            'isLocked': false,
            'equippedSlotId': 'weapon',
            'mainStatType': 'flat_strike',
            'mainStatValue': 25.0,
            'substatsJson': '[]',
            'uniqueEffectId': null,
          },
          <String, Object?>{
            'id': 'art_dup_2',
            'setPathId': 'warrior',
            'slotId': 'weapon',
            'rarityId': 'blue',
            'itemFloor': 15,
            'enhanceLevel': 0,
            'isLocked': false,
            'equippedSlotId': 'weapon',
            'mainStatType': 'flat_strike',
            'mainStatValue': 35.0,
            'substatsJson': '[]',
            'uniqueEffectId': null,
          },
        ];
        await expectImportRejected(
          _recomputeSignedEnvelope(dupEquipped),
          'invalid_equipped_slot',
        );

        // Confirm DB remained completely intact after all failed imports
        expect((await db.getProfile()).currentFloor, 15);
      },
    );
  });
}
