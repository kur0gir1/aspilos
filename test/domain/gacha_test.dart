import 'dart:math' as math;

import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/combat_engine.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/gacha.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GachaEngine pity & 50/50 rules', () {
    test('soft pity starts at 35 and hard pity guarantees at 50', () {
      expect(GachaEngine.highTierProbability(1), closeTo(0.02, 1e-9));
      expect(GachaEngine.highTierProbability(34), closeTo(0.02, 1e-9));
      expect(
        GachaEngine.highTierProbability(35),
        greaterThan(kGachaBaseHighTierRate),
      );
      expect(GachaEngine.highTierProbability(50), equals(1.0));
    });

    test('50/50 loss sets guarantee and next class hit guarantees Myth Class', () {
      // Put pity at 49 so next single pull is guaranteed to hit Class tier.
      var state = CombatState.initial(nowEpochMs: 1000).copyWith(
        oracleInk: 10000,
        gachaBanners: const <GachaBannerId, GachaBannerState>{
          GachaBannerId.mythClass: GachaBannerState(
            bannerId: GachaBannerId.mythClass,
            pityCount: 49,
          ),
          GachaBannerId.artifactSummon: GachaBannerState(
            bannerId: GachaBannerId.artifactSummon,
          ),
        },
      );

      // Search for a seed that loses 50/50 on the 50th pull.
      CombatState? afterLoss;
      for (var seed = 0; seed < 50; seed++) {
        final outcome = CombatEngine.pullMythBanner(
          state,
          1,
          random: math.Random(seed),
        );
        final entry = outcome.result!.entries.single;
        if (entry.tier == GachaOutcomeTier.standardClass) {
          afterLoss = outcome.state;
          expect(entry.pathId!.isMythic, isFalse);
          expect(entry.newConstellationLevel, equals(1));
          expect(
            outcome
                .state
                .gachaBanners[GachaBannerId.mythClass]!
                .guaranteedFeatured,
            isTrue,
          );
          break;
        }
      }
      expect(afterLoss, isNotNull);

      // Next guaranteed 50th pull must yield a Myth Class and clear guarantee.
      final readyForGuarantee = afterLoss!.copyWith(
        gachaBanners: <GachaBannerId, GachaBannerState>{
          GachaBannerId.mythClass: afterLoss
              .gachaBanners[GachaBannerId.mythClass]!
              .copyWith(pityCount: 49),
          GachaBannerId.artifactSummon:
              afterLoss.gachaBanners[GachaBannerId.artifactSummon]!,
        },
      );
      final guaranteedOutcome = CombatEngine.pullMythBanner(
        readyForGuarantee,
        1,
        random: math.Random(7),
      );
      final mythEntry = guaranteedOutcome.result!.entries.single;
      expect(mythEntry.tier, equals(GachaOutcomeTier.mythClass));
      expect(mythEntry.pathId!.isMythic, isTrue);
      expect(mythEntry.wasNewUnlock, isTrue);
      expect(
        guaranteedOutcome.state.paths[mythEntry.pathId!]!.isUnlocked,
        isTrue,
      );
      expect(
        guaranteedOutcome
            .state
            .gachaBanners[GachaBannerId.mythClass]!
            .guaranteedFeatured,
        isFalse,
      );
    });

    test('locked Myth Class cannot be selected until unlocked', () {
      final state = CombatState.initial(nowEpochMs: 1000);
      expect(state.paths[PathId.musashi]!.isUnlocked, isFalse);
      final unchanged = CombatEngine.switchPath(state, PathId.musashi);
      expect(unchanged.activePath, equals(PathId.warrior));
    });

    test(
      'startup 1,000 pulls unlock 200 per 10 floors (F10..F50) once each',
      () {
        var state = CombatState.initial(nowEpochMs: 1000)
            .copyWith(highestFloor: 50);
        for (var i = 0; i < kStartupPullMilestoneFloors.length; i++) {
          expect(state.canClaimPullMilestone(i), isTrue);
          state = CombatEngine.claimPullMilestone(state, i);
          expect(state.canClaimPullMilestone(i), isFalse);
        }
        expect(state.oracleInk, equals(1000 * kMythPullCost));
        // Re-claiming is a no-op.
        final again = CombatEngine.claimPullMilestone(state, 0);
        expect(again.oracleInk, equals(state.oracleInk));
      },
    );

    test('Relic Forge 10x pull respects active path and 50-pull hard pity', () {
      final state = CombatState.initial(nowEpochMs: 1000).copyWith(
        highestFloor: 60, // Red, Orange, Yellow, Green unlocked
        relicShards: 500,
        activePath: PathId.mage,
        gachaBanners: const <GachaBannerId, GachaBannerState>{
          GachaBannerId.mythClass: GachaBannerState(
            bannerId: GachaBannerId.mythClass,
          ),
          GachaBannerId.artifactSummon: GachaBannerState(
            bannerId: GachaBannerId.artifactSummon,
            pityCount: 49,
          ),
        },
      );
      final outcome = CombatEngine.pullArtifactBanner(
        state,
        10,
        random: math.Random(42),
      );
      expect(outcome.result, isNotNull);
      expect(outcome.result!.entries.length, equals(10));
      expect(
        outcome.result!.entries.every(
          (e) => e.artifact!.setPath == PathId.mage,
        ),
        isTrue,
      );
      // 1st pull hit hard pity 50 → guaranteed top unlocked rarity (Green).
      expect(
        outcome.result!.entries.first.artifact!.rarity,
        equals(ArtifactRarity.green),
      );
      expect(outcome.state.relicShards, equals(250));
    });
  });

  group('+5 artifact substat breakpoints', () {
    test('substat upgrades only on +5 breakpoints and survives reforge', () {
      var item = ArtifactGenerator.rollWithRarity(
        floor: 250,
        rarity: ArtifactRarity.white,
        setPath: PathId.warrior,
        random: math.Random(1),
        id: 'bp_test_1',
      );
      final initialTotal = item.substats.fold<double>(
        0.0,
        (s, r) => s + r.value,
      );

      for (var step = 1; step <= 4; step++) {
        item = ArtifactEnhancer.enhance(item, random: math.Random(10 + step));
        expect(
          item.substats.fold<int>(0, (s, r) => s + r.upgradeCount),
          equals(0),
        );
      }

      // Hit +5 breakpoint: exactly 1 substat gets an upgrade roll.
      item = ArtifactEnhancer.enhance(item, random: math.Random(99));
      expect(item.enhanceLevel, equals(5));
      expect(
        item.substats.fold<int>(0, (s, r) => s + r.upgradeCount),
        equals(1),
      );
      expect(
        item.substats.fold<double>(0.0, (s, r) => s + r.value),
        greaterThan(initialTotal),
      );

      // Reforging preserves earned +5 breakpoint rolls (1 roll at +5).
      final reforged = ArtifactEnhancer.reforge(item, math.Random(123));
      expect(
        reforged.substats.fold<int>(0, (s, r) => s + r.upgradeCount),
        equals(1),
      );
    });
  });
}
