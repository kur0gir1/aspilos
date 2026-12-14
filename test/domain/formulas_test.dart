import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('health ramps smoothly and seal drops saturate', () {
    expect(mobHealth(51).ratioTo(mobHealth(50)), inInclusiveRange(1.14, 1.18));
    expect(
      mobHealth(101).ratioTo(mobHealth(100)),
      inInclusiveRange(1.22, 1.24),
    );
    expect(bossSealDrop(100000), 500000);
  });
  group('Progression formulas', () {
    test('isBossFloor triggers strictly on positive multiples of 10', () {
      expect(isBossFloor(0), isFalse);
      expect(isBossFloor(1), isFalse);
      expect(isBossFloor(9), isFalse);
      expect(isBossFloor(10), isTrue);
      expect(isBossFloor(11), isFalse);
      expect(isBossFloor(100), isTrue);
    });

    test('mobHealth and bossHealth scale cleanly including floor 10000', () {
      expect(mobHealth(1).toDouble(), closeTo(114.0, 1e-6));
      expect(bossHealth(10).ratioTo(mobHealth(10)), closeTo(10.0, 1e-9));

      final f10k = mobHealth(10000);
      expect(f10k.isZero, isFalse);
      expect(f10k.exponent, greaterThan(570));
    });

    test('bossArmorMitigation scales by 5% per 50 floors and caps at 60%', () {
      expect(bossArmorMitigation(10), 0.0);
      expect(bossArmorMitigation(50), closeTo(0.05, 1e-9));
      expect(bossArmorMitigation(300), closeTo(0.30, 1e-9));
      expect(bossArmorMitigation(600), closeTo(0.60, 1e-9));
      expect(bossArmorMitigation(1000), closeTo(0.60, 1e-9));
    });

    test('pathExpRequired sums to ~2.05e6 across levels 1..99', () {
      var total = BigNum.zero;
      for (var level = 1; level < kMaxPathLevel; level++) {
        total += pathExpRequired(level);
      }
      expect(total.toDouble(), closeTo(2053004.52, 1.0));
    });

    test('floorMaterialDrop, goldDrop, mobExpDrop, statUpgradeCost, and globalResonance match spec', () {
      expect(floorMaterialDrop(1).toDouble(), closeTo(5.0, 1e-9));
      expect(
        floorMaterialDrop(
          100,
          isBoss: true,
          materialMultiplier: 1.35,
        ).toDouble(),
        greaterThan(6000.0),
      );
      expect(classLevelMaterialMultiplier(1), closeTo(1.0, 1e-9));
      expect(classLevelMaterialMultiplier(100), closeTo(5.95, 1e-9));

      expect(goldDrop(1).toDouble(), closeTo(25.0, 1e-9));
      expect(goldDrop(1, isBoss: true).toDouble(), closeTo(125.0, 1e-9));
      expect(mobExpDrop(1).toDouble(), closeTo(50.0, 1e-9));
      expect(mobExpDrop(1, isBoss: true).toDouble(), closeTo(250.0, 1e-9));
      expect(mobExpDrop(100) > mobExpDrop(50).scale(10.0), isTrue);

      expect(statUpgradeCost(0).toDouble(), closeTo(5.0, 1e-9));
      expect(
        statUpgradeCost(0, costMultiplier: 0.80).toDouble(),
        closeTo(4.0, 1e-9),
      );

      expect(globalResonance(0).toDouble(), closeTo(1.0, 1e-9));
      expect(globalResonance(1).toDouble(), closeTo(1.45, 1e-9));
      expect(globalResonance(6).toDouble(), closeTo(9.294114, 1e-4));
    });

    test('Discipline Sockets unlock automatically per maxed class with no 5-slot cap', () {
      expect(unlockedSocketCount(0), 0);
      expect(unlockedSocketCount(1), 1);
      expect(unlockedSocketCount(5), 5);
      expect(unlockedSocketCount(10), 10);
      expect(unlockedSocketCount(PathId.values.length), PathId.values.length);
      expect(unlockedSocketCount(999), PathId.values.length);
      expect(isSocketUnlocked(0, 0), isFalse);
      expect(isSocketUnlocked(0, 1), isTrue);
      expect(isSocketUnlocked(5, 5), isFalse);
      expect(isSocketUnlocked(5, 6), isTrue);
    });

    test(
      'estimateBossKillSeconds applies Scribe, Warrior, and Cook synergies',
      () {
        final dps =
            bossHealth(100) / BigNum.fromInt(40); // Baseline ~40s (fails 30s)
        final baseTime = estimateBossKillSeconds(
          floor: 100,
          baseDps: dps,
          equippedUltimates: const <PathId>{},
        );
        expect(baseTime, greaterThan(30.0));

        final synergizedTime = estimateBossKillSeconds(
          floor: 100,
          baseDps: dps,
          equippedUltimates: const <PathId>{
            PathId.scribe,
            PathId.warrior,
            PathId.cook,
          },
          armorShred: 0.10,
        );
        expect(synergizedTime, lessThan(30.0));
      },
    );
  });
}
