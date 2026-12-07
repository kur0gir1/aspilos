import 'dart:math' as math;

import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:flutter_test/flutter_test.dart';

ArtifactItem _makeArtifact({
  required String id,
  required PathId setPath,
  required ArtifactSlot slot,
  ArtifactRarity rarity = ArtifactRarity.red,
  int itemFloor = 1,
  int enhanceLevel = 0,
  bool isLocked = false,
  ArtifactSlot? equippedSlot,
  ArtifactStatRoll? mainStat,
  List<ArtifactStatRoll> substats = const <ArtifactStatRoll>[],
  UniqueEffectId? uniqueEffect,
}) {
  return ArtifactItem(
    id: id,
    setPath: setPath,
    slot: slot,
    rarity: rarity,
    itemFloor: itemFloor,
    enhanceLevel: enhanceLevel,
    isLocked: isLocked,
    equippedSlot: equippedSlot,
    mainStat:
        mainStat ??
        ArtifactStatRoll(type: slot.mainStatPool.first, value: 10.0),
    substats: substats,
    uniqueEffect: uniqueEffect,
  );
}

void main() {
  group('ArtifactRarity & floor unlocks', () {
    test('defines exact 10 tiers with ROYGBIV + W/B/Rainbow ladder', () {
      expect(ArtifactRarity.values.length, 10);
      expect(kMaxArtifactBagCapacity, 100);
      expect(kMaxArtifactEnhanceLevel, 50);

      final expected =
          <
            (ArtifactRarity, int, String, int, double, int, int, int, bool, int)
          >[
            (ArtifactRarity.red, 0, 'R1 RED', 1, 1.0, 1, 15, 0, false, 5),
            (
              ArtifactRarity.orange,
              1,
              'R2 ORANGE',
              15,
              1.3,
              1,
              30,
              0,
              false,
              10,
            ),
            (
              ArtifactRarity.yellow,
              2,
              'R3 YELLOW',
              35,
              1.7,
              2,
              55,
              0,
              false,
              15,
            ),
            (ArtifactRarity.green, 3, 'R4 GREEN', 60, 2.2, 2, 95, 0, false, 20),
            (ArtifactRarity.blue, 4, 'R5 BLUE', 90, 2.9, 3, 150, 0, false, 25),
            (
              ArtifactRarity.indigo,
              5,
              'R6 INDIGO',
              130,
              3.8,
              3,
              240,
              0,
              false,
              30,
            ),
            (
              ArtifactRarity.violet,
              6,
              'R7 VIOLET',
              180,
              5.0,
              4,
              380,
              1,
              false,
              35,
            ),
            (
              ArtifactRarity.white,
              7,
              'R8 WHITE',
              250,
              7.0,
              4,
              600,
              2,
              true,
              40,
            ),
            (
              ArtifactRarity.black,
              8,
              'R9 BLACK',
              350,
              10.0,
              4,
              950,
              4,
              true,
              45,
            ),
            (
              ArtifactRarity.rainbow,
              9,
              'R10 RAINBOW',
              500,
              15.0,
              4,
              1500,
              8,
              true,
              50,
            ),
          ];

      for (final row in expected) {
        final r = row.$1;
        expect(r.tierIndex, row.$2);
        expect(r.tag, row.$3);
        expect(r.minFloor, row.$4);
        expect(r.scale, row.$5);
        expect(r.substatCount, row.$6);
        expect(r.salvageDust, row.$7);
        expect(r.salvageReforgeStones, row.$8);
        expect(r.hasUniqueEffect, row.$9);
        expect(r.maxEnhanceLevel, row.$10);
      }
    });

    test('eligibleRaritiesForFloor gates tiers strictly by minFloor', () {
      expect(eligibleRaritiesForFloor(1), <ArtifactRarity>[ArtifactRarity.red]);
      expect(eligibleRaritiesForFloor(14), <ArtifactRarity>[
        ArtifactRarity.red,
      ]);
      expect(eligibleRaritiesForFloor(15), <ArtifactRarity>[
        ArtifactRarity.red,
        ArtifactRarity.orange,
      ]);
      expect(eligibleRaritiesForFloor(250).last, ArtifactRarity.white);
      expect(eligibleRaritiesForFloor(350).last, ArtifactRarity.black);
      expect(eligibleRaritiesForFloor(500).length, 10);
    });

    test('ArtifactGenerator rolls class-locked floor-gated items with distinct substats', () {
      final rng = math.Random(42);
      final f1 = ArtifactGenerator.rollFromFloor(
        floor: 1,
        setPath: PathId.mage,
        random: rng,
        id: 'art_f1',
      );
      expect(f1.setPath, PathId.mage);
      expect(f1.rarity, ArtifactRarity.red);
      expect(f1.substats.length, 1);
      expect(f1.substats.first.type, isNot(f1.mainStat.type));
      expect(f1.uniqueEffect, isNull);
      expect(f1.slot.mainStatPool, contains(f1.mainStat.type));

      final rolledRarities = <ArtifactRarity>{};
      for (var i = 0; i < 400; i++) {
        final targetPath = PathId.values[i % PathId.values.length];
        final item = ArtifactGenerator.rollFromFloor(
          floor: 500,
          setPath: targetPath,
          random: rng,
          id: 'art_$i',
        );
        expect(item.setPath, targetPath);
        rolledRarities.add(item.rarity);
        expect(item.substats.length, item.rarity.substatCount);
        final subTypes = item.substats.map((s) => s.type).toSet();
        expect(subTypes.length, item.substats.length);
        expect(subTypes, isNot(contains(item.mainStat.type)));
        expect(item.uniqueEffect != null, item.rarity.hasUniqueEffect);
      }
      expect(rolledRarities, containsAll(ArtifactRarity.values));
    });
  });

  group('ArtifactItem & Class-Locked Sets', () {
    test(
      'kSetCatalog covers all 6 Paths and JSON roundtrip preserves fields',
      () {
        expect(kSetCatalog.keys, containsAll(PathId.values));
        final item = _makeArtifact(
          id: 'item_99',
          setPath: PathId.scribe,
          slot: ArtifactSlot.scroll,
          rarity: ArtifactRarity.rainbow,
          itemFloor: 520,
          enhanceLevel: 10,
          isLocked: true,
          equippedSlot: ArtifactSlot.scroll,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.bossDamagePercent,
            value: 80.0,
          ),
          substats: const <ArtifactStatRoll>[
            ArtifactStatRoll(type: ArtifactStatType.strikePercent, value: 30.0),
          ],
          uniqueEffect: UniqueEffectId.bossBane,
        );

        expect(item.effectiveMainValue, closeTo(80.0 * 1.8, 1e-9));
        expect(item.powerScore, greaterThan(10000.0));

        final decoded = ArtifactItem.fromJson(item.toJson());
        expect(decoded.id, item.id);
        expect(decoded.setPath, item.setPath);
        expect(decoded.slot, item.slot);
        expect(decoded.rarity, item.rarity);
        expect(decoded.itemFloor, item.itemFloor);
        expect(decoded.enhanceLevel, item.enhanceLevel);
        expect(decoded.isLocked, isTrue);
        expect(decoded.equippedSlot, ArtifactSlot.scroll);
        expect(decoded.mainStat, item.mainStat);
        expect(decoded.substats, item.substats);
        expect(decoded.uniqueEffect, UniqueEffectId.bossBane);

        // Legacy Red item with enhanceLevel > 5 clamps cleanly to Red's +5 cap.
        final legacyRedJson = _makeArtifact(
          id: 'legacy_red',
          setPath: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.red,
          enhanceLevel: 15,
        ).toJson();
        final clampedRed = ArtifactItem.fromJson(legacyRedJson);
        expect(clampedRed.enhanceLevel, ArtifactRarity.red.maxEnhanceLevel);
        expect(clampedRed.isMaxEnhanced, isTrue);
      },
    );

    test('computeActiveSetBonuses enforces active class set and ignores off-class pieces', () {
      final warriorFourPlusOffClass = <ArtifactSlot, ArtifactItem?>{
        ArtifactSlot.weapon: _makeArtifact(
          id: '1',
          setPath: PathId.warrior,
          slot: ArtifactSlot.weapon,
        ),
        ArtifactSlot.inkstone: _makeArtifact(
          id: '2',
          setPath: PathId.warrior,
          slot: ArtifactSlot.inkstone,
        ),
        ArtifactSlot.seal: _makeArtifact(
          id: '3',
          setPath: PathId.warrior,
          slot: ArtifactSlot.seal,
        ),
        ArtifactSlot.scroll: _makeArtifact(
          id: '4',
          setPath: PathId.warrior,
          slot: ArtifactSlot.scroll,
        ),
        ArtifactSlot.mantle: _makeArtifact(
          id: '5',
          setPath: PathId.rogue,
          slot: ArtifactSlot.mantle,
        ),
      };

      final bonuses = computeActiveSetBonuses(
        warriorFourPlusOffClass,
        activePath: PathId.warrior,
      );
      expect(bonuses, hasLength(1));
      expect(bonuses.first.pathId, PathId.warrior);
      expect(bonuses.first.pieceCount, 4);
      expect(bonuses.first.hasTwoPiece, isTrue);
      expect(bonuses.first.hasFourPiece, isTrue);

      // Off-class pieces never grant set bonuses to the active class
      final mixed = <ArtifactSlot, ArtifactItem?>{
        ArtifactSlot.weapon: _makeArtifact(
          id: 'a',
          setPath: PathId.mage,
          slot: ArtifactSlot.weapon,
        ),
        ArtifactSlot.inkstone: _makeArtifact(
          id: 'b',
          setPath: PathId.mage,
          slot: ArtifactSlot.inkstone,
        ),
        ArtifactSlot.seal: _makeArtifact(
          id: 'c',
          setPath: PathId.cook,
          slot: ArtifactSlot.seal,
        ),
        ArtifactSlot.scroll: _makeArtifact(
          id: 'd',
          setPath: PathId.cook,
          slot: ArtifactSlot.scroll,
        ),
      };
      final mageOnly = computeActiveSetBonuses(mixed, activePath: PathId.mage);
      expect(mageOnly, hasLength(1));
      expect(mageOnly.first.pathId, PathId.mage);
      expect(mageOnly.first.hasTwoPiece, isTrue);
      expect(mageOnly.first.hasFourPiece, isFalse);
    });
  });

  group('ArtifactEnhancer & Unique Effects', () {
    test(
      'enhance progresses to per-rarity maxEnhanceLevel with monotonic costs',
      () {
        for (final rarity in <ArtifactRarity>[
          ArtifactRarity.red,
          ArtifactRarity.blue,
          ArtifactRarity.rainbow,
        ]) {
          var item = _makeArtifact(
            id: 'enh_${rarity.id}',
            setPath: PathId.warrior,
            slot: ArtifactSlot.weapon,
            rarity: rarity,
            mainStat: const ArtifactStatRoll(
              type: ArtifactStatType.flatStrike,
              value: 100.0,
            ),
          );

          BigNum prevCost = BigNum.zero;
          for (var lvl = 0; lvl < rarity.maxEnhanceLevel; lvl++) {
            expect(item.isMaxEnhanced, isFalse);
            final cost = ArtifactEnhancer.enhanceCost(item);
            expect(cost > prevCost, isTrue);
            prevCost = cost;
            item = ArtifactEnhancer.enhance(item);
            expect(item.enhanceLevel, lvl + 1);
          }

          expect(item.enhanceLevel, rarity.maxEnhanceLevel);
          expect(item.isMaxEnhanced, isTrue);
          expect(
            item.effectiveMainValue,
            closeTo(100.0 * (1.0 + 0.08 * rarity.maxEnhanceLevel), 1e-9),
          );
          expect(ArtifactEnhancer.enhanceCost(item), BigNum.zero);

          final capped = ArtifactEnhancer.enhance(item);
          expect(capped.enhanceLevel, rarity.maxEnhanceLevel);
        }
      },
    );

    test('salvageReward grants dust and Violet+ Reforge Stones', () {
      for (final rarity in ArtifactRarity.values) {
        final item = _makeArtifact(
          id: 'sal_${rarity.id}',
          setPath: PathId.blacksmith,
          slot: ArtifactSlot.mantle,
          rarity: rarity,
        );
        final reward = ArtifactEnhancer.salvageReward(item);
        expect(reward.dust.toDouble(), closeTo(rarity.salvageDust, 1e-9));
        expect(reward.reforgeStones, rarity.salvageReforgeStones);
      }

      final boosted = ArtifactEnhancer.salvageReward(
        _makeArtifact(
          id: 'sal_enh',
          setPath: PathId.cook,
          slot: ArtifactSlot.seal,
          rarity: ArtifactRarity.violet,
          enhanceLevel: 5,
        ),
        yieldMultiplier: 1.5,
      );
      expect(
        boosted.dust.toDouble(),
        closeTo(((380 + 5 * 7 * 3) * 1.5).floorToDouble(), 1e-9),
      );
      expect(boosted.reforgeStones, 1);
    });

    test(
      'reforge rerolls White/Black/Rainbow and refuses locked or Violet-',
      () {
        final rng = math.Random(123);
        final violet = _makeArtifact(
          id: 'v1',
          setPath: PathId.rogue,
          slot: ArtifactSlot.seal,
          rarity: ArtifactRarity.violet,
          itemFloor: 200,
          substats: const <ArtifactStatRoll>[
            ArtifactStatRoll(type: ArtifactStatType.flatStrike, value: 12.0),
          ],
        );
        expect(ArtifactEnhancer.reforge(violet, rng), same(violet));

        final lockedWhite = _makeArtifact(
          id: 'w_lock',
          setPath: PathId.rogue,
          slot: ArtifactSlot.seal,
          rarity: ArtifactRarity.white,
          itemFloor: 260,
          isLocked: true,
          substats: const <ArtifactStatRoll>[
            ArtifactStatRoll(type: ArtifactStatType.flatStrike, value: 12.0),
          ],
          uniqueEffect: UniqueEffectId.inkEcho,
        );
        expect(ArtifactEnhancer.reforge(lockedWhite, rng), same(lockedWhite));

        final white = lockedWhite.copyWith(isLocked: false);
        final reforged = ArtifactEnhancer.reforge(white, rng);
        expect(reforged.substats, hasLength(4));
        expect(reforged.uniqueEffect, isNotNull);
        expect(reforged.substats, isNot(equals(white.substats)));
      },
    );

    test('UniqueEffectId scales White -> Black -> Rainbow(M)', () {
      final wDesc = UniqueEffectId.prismaticSurge.describeForRarity(
        ArtifactRarity.white,
      );
      final bDesc = UniqueEffectId.prismaticSurge.describeForRarity(
        ArtifactRarity.black,
      );
      final r0 = UniqueEffectId.prismaticSurge.describeForRarity(
        ArtifactRarity.rainbow,
        masteredCount: 0,
      );
      final r6 = UniqueEffectId.prismaticSurge.describeForRarity(
        ArtifactRarity.rainbow,
        masteredCount: 6,
      );
      expect(wDesc, contains('15%'));
      expect(bDesc, contains('30%'));
      expect(r0, contains('35%'));
      expect(r6, contains('125%'));
    });
  });

  group('Currencies & PlayerStatSummary', () {
    test('BaseStatType enforces unlimited vs capped stats and cost curves', () {
      expect(BaseStatType.strike.maxLevel, isNull);
      expect(BaseStatType.goldGain.maxLevel, isNull);
      expect(BaseStatType.attackSpeed.maxLevel, isNotNull);
      expect(BaseStatType.critChance.maxLevel, isNotNull);
      expect(BaseStatType.critMultiplier.maxLevel, isNotNull);

      expect(
        BaseStatType.strike.costForLevel(10) >
            BaseStatType.strike.costForLevel(0),
        isTrue,
      );
      expect(
        BaseStatType.critChance.costForLevel(BaseStatType.critChance.maxLevel!),
        BigNum.zero,
      );
      expect(
        BaseStatType.critChance.bonusAtLevel(999),
        closeTo(
          BaseStatType.critChance.bonusAtLevel(
            BaseStatType.critChance.maxLevel!,
          ),
          1e-9,
        ),
      );
    });

    test('ShrineType scales Boss Seal costs and respects max caps', () {
      expect(ShrineType.bossTimer.maxLevel, 40);
      expect(ShrineType.bossTimer.bonusAtLevel(40), closeTo(80.0, 1e-9));
      expect(ShrineType.offlineCap.maxLevel, 36);
      expect(ShrineType.offlineCap.bonusAtLevel(12), closeTo(43200.0, 1e-9));
      expect(ShrineType.strikeAmplifier.maxLevel, 100);
      expect(ShrineType.bossSlayer.maxLevel, 100);
      expect(ShrineType.critPower.maxLevel, 100);
      expect(ShrineType.materialHarvest.maxLevel, 100);
      expect(ShrineType.bossTimer.sealCostForLevel(0), greaterThan(0));
      expect(
        ShrineType.bossTimer.sealCostForLevel(ShrineType.bossTimer.maxLevel),
        0,
      );
    });

    test('PlayerStatSummary.compute combines Gold, Artifacts, Sets, Uniques, Shrines, and M', () {
      final equipped = <ArtifactSlot, ArtifactItem?>{
        ArtifactSlot.weapon: _makeArtifact(
          id: 'eq_w',
          setPath: PathId.warrior,
          slot: ArtifactSlot.weapon,
          rarity: ArtifactRarity.rainbow,
          enhanceLevel: 10,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.flatStrike,
            value: 100.0,
          ),
          substats: const <ArtifactStatRoll>[
            ArtifactStatRoll(
              type: ArtifactStatType.critChancePercent,
              value: 5.0,
            ),
          ],
          uniqueEffect: UniqueEffectId.prismaticSurge,
        ),
        ArtifactSlot.inkstone: _makeArtifact(
          id: 'eq_i',
          setPath: PathId.warrior,
          slot: ArtifactSlot.inkstone,
          rarity: ArtifactRarity.black,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.strikePercent,
            value: 40.0,
          ),
          uniqueEffect: UniqueEffectId.bossBane,
        ),
        ArtifactSlot.seal: _makeArtifact(
          id: 'eq_s',
          setPath: PathId.warrior,
          slot: ArtifactSlot.seal,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.attackSpeedPercent,
            value: 20.0,
          ),
        ),
        ArtifactSlot.scroll: _makeArtifact(
          id: 'eq_sc',
          setPath: PathId.warrior,
          slot: ArtifactSlot.scroll,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.bossDamagePercent,
            value: 25.0,
          ),
        ),
        ArtifactSlot.mantle: _makeArtifact(
          id: 'eq_m',
          setPath: PathId.warrior,
          slot: ArtifactSlot.mantle,
          rarity: ArtifactRarity.white,
          mainStat: const ArtifactStatRoll(
            type: ArtifactStatType.goldPercent,
            value: 30.0,
          ),
          uniqueEffect: UniqueEffectId.gildedSeal,
        ),
      };

      final summary = PlayerStatSummary.compute(
        baseStatLevels: const <BaseStatType, int>{
          BaseStatType.strike: 4, // +20 flat
          BaseStatType.attackSpeed: 5, // +0.10 aps
          BaseStatType.critChance: 5, // +0.05 crit
          BaseStatType.critMultiplier: 4, // +0.20x crit mult
          BaseStatType.goldGain: 5, // +0.50 gold mult
        },
        shrineLevels: const <ShrineType, int>{
          ShrineType.artifactDrop: 5, // +0.05
          ShrineType.bossTimer: 10, // +10s -> 40s
          ShrineType.offlineCap: 12, // +12h -> 86400s (24h)
          ShrineType.goldMultiplier: 4, // +0.60
          ShrineType.salvageYield: 6, // +0.30 -> 1.30x
        },
        equippedArtifacts: equipped,
        masteredCount: 4,
        activePath: PathId.warrior,
        activePathStatLevel: 0,
      );

      final expectedWeaponFlat = 100.0 * 1.8 * kArtifactStatScaleBoost;
      final expectedFlat =
          kBaseStrike +
          BaseStatType.strike.bigBonusAtLevel(4).toDouble() +
          expectedWeaponFlat;
      expect(summary.totalFlatStrike.toDouble(), closeTo(expectedFlat, 1e-4));
      // Inkstone (40% * 2.5 = 1.00) + Warrior 2pc 25% + Prismatic Surge Rainbow(M=4 -> 95% * 2.5 = 2.375)
      expect(
        summary.strikePercentBonus,
        closeTo(
          0.40 * kArtifactStatScaleBoost +
              0.25 +
              0.95 * kArtifactStatScaleBoost,
          1e-6,
        ),
      );
      // Base 1.0 + Gold (5 * 0.05 = 0.25) + Seal (0.20 * 2.5 = 0.50) = 1.75
      expect(
        summary.attackSpeed,
        closeTo(
          1.0 +
              BaseStatType.attackSpeed.bonusAtLevel(5) +
              0.20 * kArtifactStatScaleBoost,
          1e-6,
        ),
      );
      // Base 0.10 + Gold (5 * 0.02 = 0.10) + Sub (0.05 * 2.5 = 0.125) = 0.325
      expect(
        summary.critChance,
        closeTo(
          0.10 +
              BaseStatType.critChance.bonusAtLevel(5) +
              0.05 * kArtifactStatScaleBoost,
          1e-6,
        ),
      );
      // Base 2.0 + Gold critMult(4) + Warrior 4pc 0.15
      expect(
        summary.critMultiplier,
        closeTo(2.0 + BaseStatType.critMultiplier.bonusAtLevel(4) + 0.15, 1e-6),
      );
      // 1.0 + Scroll (0.25 * 2.5) + Warrior 4pc 0.40 + Boss Bane Black (0.45 * 2.5)
      expect(
        summary.bossDamageMult,
        closeTo(
          1.0 +
              0.25 * kArtifactStatScaleBoost +
              0.40 +
              0.45 * kArtifactStatScaleBoost,
          1e-6,
        ),
      );
      // 1.0 + Gold + Shrine + Mantle + Gilded Seal White
      expect(
        summary.goldMultiplier,
        closeTo(
          1.0 +
              BaseStatType.goldGain.bonusAtLevel(5) +
              ShrineType.goldMultiplier.bonusAtLevel(4) +
              (0.30 + 0.25) * kArtifactStatScaleBoost,
          1e-6,
        ),
      );
      // 1.0 + Gilded Seal White (0.25 * 2.5)
      expect(
        summary.materialMultiplier,
        closeTo(1.0 + 0.25 * kArtifactStatScaleBoost, 1e-6),
      );
      // 0.12 base + 5 * 0.02 shrine = 0.22
      expect(
        summary.artifactDropChance,
        closeTo(0.12 + ShrineType.artifactDrop.bonusAtLevel(5), 1e-6),
      );
      expect(
        summary.bossTimerSeconds,
        closeTo(30.0 + ShrineType.bossTimer.bonusAtLevel(10), 1e-9),
      );
      expect(summary.offlineCapSeconds, 86400);
      expect(
        summary.salvageYieldMultiplier,
        closeTo(1.0 + ShrineType.salvageYield.bonusAtLevel(6), 1e-6),
      );
      expect(
        summary.globalResonance.toDouble(),
        closeTo(globalResonance(4).toDouble(), 1e-6),
      );
      expect(summary.activeSetBonuses, hasLength(1));
      expect(summary.activeSetBonuses.first.hasFourPiece, isTrue);
      expect(summary.effectiveDps > BigNum.zero, isTrue);
    });

    test(
      'applies permanent Path level-up base stat growth across all stats',
      () {
        final baseline = PlayerStatSummary.compute(totalPathLevelUps: 0);
        final leveled = PlayerStatSummary.compute(totalPathLevelUps: 10);

        expect(leveled.totalPathLevelUps, 10);
        final expectedStrikeBonus = characterLevelStrikeBonus(10).toDouble();
        expect(
          leveled.pathLevelUpStrikeBonus.toDouble(),
          closeTo(expectedStrikeBonus, 1e-6),
        );
        expect(
          leveled.pathLevelUpApsBonus,
          closeTo(10 * kPathLevelUpApsBonus, 1e-9),
        );
        expect(
          leveled.pathLevelUpCritChanceBonus,
          closeTo(10 * kPathLevelUpCritChanceBonus, 1e-9),
        );
        expect(
          leveled.pathLevelUpCritMultBonus,
          closeTo(10 * kPathLevelUpCritMultBonus, 1e-9),
        );
        expect(
          leveled.totalFlatStrike.toDouble() -
              baseline.totalFlatStrike.toDouble(),
          closeTo(expectedStrikeBonus, 1e-6),
        );
        expect(
          leveled.attackSpeed - baseline.attackSpeed,
          closeTo(10 * kPathLevelUpApsBonus, 1e-9),
        );
        expect(
          leveled.critChance - baseline.critChance,
          closeTo(10 * kPathLevelUpCritChanceBonus, 1e-9),
        );
        expect(
          leveled.critMultiplier - baseline.critMultiplier,
          closeTo(10 * kPathLevelUpCritMultBonus, 1e-9),
        );
        expect(leveled.effectiveDps > baseline.effectiveDps, isTrue);
      },
    );

    test('ClassLevelMatMult scales materialMultiplier from 1.00x at L=1 to 5.95x at L=100', () {
      expect(classLevelMaterialMultiplier(1), closeTo(1.0, 1e-9));
      expect(classLevelMaterialMultiplier(100), closeTo(5.95, 1e-9));

      final lv1 = PlayerStatSummary.compute(activePathLevel: 1);
      final lv100 = PlayerStatSummary.compute(
        activePathLevel: 100,
        equippedUltimates: const <PathId>{PathId.blacksmith}, // +35%
      );

      expect(lv1.classLevelMaterialMult, closeTo(1.0, 1e-9));
      expect(lv1.materialMultiplier, closeTo(1.0, 1e-9));
      expect(lv100.classLevelMaterialMult, closeTo(5.95, 1e-9));
      expect(lv100.materialMultiplier, closeTo(1.35 * 5.95, 1e-9));
    });
  });
}
