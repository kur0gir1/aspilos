import 'dart:math' as math;

import 'bignum.dart';
import 'path_id.dart';

const int kKillsPerFloor = 10;
const double kBossTimerSeconds = 30.0;
const int kMaxPathLevel = 100;

const double kBaseCost = 5.0;
const double kBaseStrike = 15.0;
const double kBaseAps = 1.0;
const double kBaseCritChance = 0.10;
const double kBaseCritMult = 2.0;

const int kMaxOfflineSeconds = 43200; // 12 hours
const double kMinOfflineModalSeconds = 30.0;
const double kMinKillSeconds = 0.25;
const double kOfflineMaterialFactor = 0.25;
const double kOfflineExpFactor = 0.50;

bool isBossFloor(int floor) => floor >= 10 && floor % 10 == 0;

/// Standard mob health: $100 \times 1.14^F \times F^{1.25}$.
BigNum mobHealth(int floor) {
  assert(floor >= 1, 'Floor must be >= 1');
  if (floor < 1) return BigNum.fromInt(100);
  return BigNum.fromInt(100) *
      BigNum.powBase(1.14, floor) *
      BigNum.powBase(floor.toDouble(), 1.25);
}

/// Boss health: $10 \times \text{HP}(F)$ on every 10th floor.
BigNum bossHealth(int floor) => mobHealth(floor) * BigNum.fromInt(10);

/// Boss armor mitigation: $\min(0.60, 0.05 \times \lfloor F / 50 \rfloor)$.
double bossArmorMitigation(int floor) {
  if (floor < 50) return 0.0;
  return math.min(0.60, 0.05 * (floor ~/ 50));
}

/// EXP required to advance from [level] ($1..99$) to `level + 1`: $50 \times 1.085^L$.
BigNum pathExpRequired(int level) {
  assert(level >= 1 && level < kMaxPathLevel, 'Path level must be in [1..99]');
  final clamped = level.clamp(1, kMaxPathLevel - 1);
  return BigNum.powBase(1.085, clamped).scale(50.0);
}

/// EXP dropped per kill on [floor]: $12 \times F^{1.10}$ ($5\times$ for bosses).
BigNum mobExpDrop(int floor, {bool isBoss = false}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  return BigNum.powBase(f.toDouble(), 1.10).scale(isBoss ? 60.0 : 12.0);
}

/// Active Path level scaling for dedicated material drops: $1 + 0.03 \times (L - 1)$.
///
/// Scales from `1.00x` at Lv. 1 to `3.97x` at Lv. 100 (`specs.md §5.4`).
double classLevelMaterialMultiplier(int pathLevel) {
  final clamped = pathLevel.clamp(1, kMaxPathLevel);
  return 1.0 + 0.03 * (clamped - 1);
}

/// Material dropped per kill on [floor]: $\max(1, \lfloor F^{0.95} / 3 \rfloor) \times \text{mult}$.
BigNum floorMaterialDrop(
  int floor, {
  bool isBoss = false,
  double materialMultiplier = 1.0,
}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  final base = BigNum.powBase(f.toDouble(), 0.95).scale(1.0 / 3.0).floor();
  final clampedBase = base < BigNum.one ? BigNum.one : base;
  final scaled = clampedBase.scale(materialMultiplier * (isBoss ? 5.0 : 1.0));
  return scaled < BigNum.one ? BigNum.one : scaled;
}

/// Gold dropped per kill on [floor]: $8 \times F^{1.05} \times \text{goldMult}$ ($5\times$ for bosses).
BigNum goldDrop(int floor, {bool isBoss = false, double goldMultiplier = 1.0}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  final safeMult = goldMultiplier.isFinite && goldMultiplier > 0.0
      ? goldMultiplier
      : 1.0;
  final amount = BigNum.powBase(
    f.toDouble(),
    1.05,
  ).scale((isBoss ? 40.0 : 8.0) * safeMult).floor();
  return amount < BigNum.one ? BigNum.one : amount;
}

/// Material cost for stat upgrade level [statLevel]: $5 \times 1.12^N \times \text{costMultiplier}$.
BigNum statUpgradeCost(int statLevel, {double costMultiplier = 1.0}) {
  assert(statLevel >= 0, 'statLevel must be >= 0');
  final n = math.max(0, statLevel);
  return BigNum.powBase(1.12, n).scale(kBaseCost * costMultiplier);
}

/// Account-wide Global Resonance multiplier: $1.25^M$.
BigNum globalResonance(int masteredPathCount) {
  final m = masteredPathCount.clamp(0, PathId.values.length);
  return BigNum.powBase(1.25, m);
}

/// Estimates seconds needed to kill the boss on [floor] given [baseDps] and Ultimates.
///
/// Accounts for Scribe (-25% boss max HP), Warrior (18% execute threshold),
/// Boss Armor mitigated by [armorShred], and Cook (+75% APS for opening 12s).
double estimateBossKillSeconds({
  required int floor,
  required BigNum baseDps,
  required Set<PathId> equippedUltimates,
  double armorShred = 0.0,
}) {
  if (baseDps.isZero) return double.infinity;

  var hpEff = bossHealth(floor);
  if (equippedUltimates.contains(PathId.scribe)) {
    hpEff = hpEff.scale(0.75);
  }
  if (equippedUltimates.contains(PathId.warrior)) {
    hpEff = hpEff.scale(0.82);
  }

  final effectiveArmor = (bossArmorMitigation(floor) - armorShred).clamp(
    0.0,
    0.60,
  );
  final dps = baseDps.scale(1.0 - effectiveArmor);
  if (dps.isZero) return double.infinity;

  final double tBoss;
  if (equippedUltimates.contains(PathId.cook)) {
    final surgeDps = dps.scale(1.75);
    final burstDamage = surgeDps.scale(12.0);
    if (hpEff <= burstDamage) {
      tBoss = hpEff.ratioTo(surgeDps);
    } else {
      tBoss = 12.0 + (hpEff - burstDamage).ratioTo(dps);
    }
  } else {
    tBoss = hpEff.ratioTo(dps);
  }

  if (!tBoss.isFinite) return double.infinity;
  return math.max(kMinKillSeconds, tBoss);
}
