import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/data/save_portability_service.dart';
import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/combat_engine.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/gacha.dart';
import 'package:aspilos/domain/grand_trial.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/domain/scribe_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Floor 51+ Exponential Resource & Artifact Scaling', () {
    test('Floors 1..50 preserve smooth polynomial baseline', () {
      expect(exponentialFloorBoost(1), BigNum.one);
      expect(exponentialFloorBoost(50), BigNum.one);
      final f1 = floorMaterialDrop(1);
      final f50 = floorMaterialDrop(50);
      expect(f1, BigNum.fromInt(5));
      expect(f50 > f1, isTrue);
      expect(bossSealDrop(50), 1);
      expect(ArtifactEnhancer.dropQuantityForFloor(50, isBoss: true), 1);
    });

    test(
      'Floor 51+ escalates exponentially without overflow up to Floor 1000',
      () {
        final f50 = floorMaterialDrop(50, activePathLevel: 100);
        final f51 = floorMaterialDrop(51, activePathLevel: 100);
        final f80 = floorMaterialDrop(80, activePathLevel: 100);
        final f100 = floorMaterialDrop(100, activePathLevel: 100);
        final f1000 = floorMaterialDrop(1000, activePathLevel: 100);

        expect(f51 > f50, isTrue);
        expect(f80 > f51, isTrue);
        expect(f100 > f80, isTrue);
        expect(f1000 > f100, isTrue);
        expect(f1000.mantissa.isFinite, isTrue);
        expect(f1000.exponent > 15, isTrue);

        // Active path level directly boosts Floor 51+ drops
        final f80Lv1 = floorMaterialDrop(80, activePathLevel: 1);
        final f80Lv100 = floorMaterialDrop(80, activePathLevel: 100);
        expect(f80Lv100 > f80Lv1, isTrue);

        // Gold, Boss Seals, and Artifact drops scale at Floor 51+
        expect(goldDrop(100) > goldDrop(50).scale(5.0), isTrue);
        expect(bossSealDrop(100) > 1, isTrue);
        expect(
          ArtifactEnhancer.dropQuantityForFloor(100, isBoss: true) >= 3,
          isTrue,
        );
      },
    );
  });

  group('Overhauled Super-Broken C1..C6 Constellations', () {
    test('C6 Standard and Mythic provide massive DPS, Specialty, Skill, and Socket power', () {
      expect(constellationSpecialtyMultiplier(6, isMythic: false), 8.5);
      expect(constellationDpsMultiplier(6, isMythic: false), 8.0);
      expect(constellationSpecialtyMultiplier(6, isMythic: true), 14.0);
      expect(constellationDpsMultiplier(6, isMythic: true), 15.0);
      expect(constellationSkillMultiplier(6, isMythic: true), 4.0);
      expect(constellationUltimateMultiplier(6, isMythic: true), 3.5);

      final mythPath = PathId.mythicPaths.first;
      final bonus = constellationBonusSockets(<PathId, int>{
        mythPath: 6,
        PathId.warrior: 6,
        PathId.mage: 6,
        PathId.rogue: 6,
      });
      expect(bonus, 2); // +1 from C6 Mythic +1 from 3 C6 Standard

      final c0Stats = PlayerStatSummary.compute(
        activePath: mythPath,
        activePathStatLevel: 20,
        activeConstellationLevel: 0,
      );
      final c6Stats = PlayerStatSummary.compute(
        activePath: mythPath,
        activePathStatLevel: 20,
        activeConstellationLevel: 6,
        constellations: <PathId, int>{mythPath: 6},
      );
      expect(c6Stats.effectiveDps > c0Stats.effectiveDps.scale(10.0), isTrue);
    });
  });

  group('Unlimited Offline 60s Grand Trials', () {
    test('Completes 60s DPS check, awards Model A rewards, and persists best damage', () {
      var state = CombatState.initial(nowEpochMs: 1000000);
      state = CombatEngine.startGrandTrial(state, GrandTrialId.slateOfAsh);
      expect(state.isInGrandTrial, isTrue);
      expect(state.activeGrandTrial!.timeRemaining, kGrandTrialDurationSeconds);

      // Simulate 60 seconds in 0.25s steps (240 steps)
      for (var i = 0; i < 245 && state.isInGrandTrial; i++) {
        state = CombatEngine.tick(
          state,
          dtSeconds: 0.25,
          nowEpochMs: 1000000 + i * 250,
        ).state;
      }

      expect(state.isInGrandTrial, isFalse);
      expect(state.lastGrandTrialResult, isNotNull);
      final result = state.lastGrandTrialResult!;
      expect(result.trialId, GrandTrialId.slateOfAsh);
      expect(result.totalDamage > BigNum.zero, isTrue);
      expect(result.gainedMaterials > BigNum.zero, isTrue);
      expect(
        state.grandTrials[GrandTrialId.slateOfAsh]!.bestDamage,
        result.totalDamage,
      );
    });

    test('Fluttering Page barrier alternates every 5 seconds', () {
      expect(GrandTrialId.flutteringPage.isBarrierActiveAt(2.0), isFalse);
      expect(GrandTrialId.flutteringPage.isBarrierActiveAt(6.0), isTrue);
      expect(GrandTrialId.flutteringPage.isBarrierActiveAt(11.0), isFalse);
    });
  });

  group('Offline Scribe Profile, Hanko Doctrine, Titles & JSON v6 Import Fix', () {
    test(
      'Hanko radical grants passive doctrine & custom characters work cleanly',
      () {
        final preset = hankoDoctrineFor('印');
        expect(preset.trialDamageBonus, 0.25);

        final custom = hankoDoctrineFor('⚡extra');
        expect(custom.radical, '⚡');
        expect(custom.apsBonus > 0, isTrue);
      },
    );

    test('SavePortabilityService sanitizes pasted code fences/smart quotes & round-trips v6', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await db.seedInitialData();

      final exported = await SavePortabilityService.exportSave(db);
      expect(exported.contains('"schemaVersion": 6'), isTrue);
      expect(exported.contains('"grandTrials"'), isTrue);
      expect(exported.contains('"scribeProfile"'), isTrue);

      // Simulate messy mobile/chat paste with BOM + markdown fences
      final messyPaste = '\uFEFF```json\n$exported\n```';
      final db2 = AppDatabase.inMemory();
      addTearDown(db2.close);
      await db2.seedInitialData();

      await SavePortabilityService.importSave(db2, messyPaste);
      final importedProfile = await db2.getScribeProfile();
      expect(importedProfile.username, 'Scribe');
      expect(importedProfile.hankoRadical, '一');
      final importedTrials = await db2.getAllGrandTrials();
      expect(importedTrials.length, GrandTrialId.values.length);
    });
  });
}
