import 'dart:math' as math;

import 'bignum.dart';
import 'path_id.dart';

const int kKillsPerFloor = 10;
const double kBossTimerSeconds = 30.0;
const int kMaxPathLevel = 100;
const int kExponentialScalingFloor = 51;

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

/// Standard mob health:
/// - Floors 1–50: $100 \times 1.14^F \times F^{1.25}$.
/// - Floors 51+: ease in the extra growth over 10 floors, then retain the late-game slope.
BigNum mobHealth(int floor) {
  assert(floor >= 1, 'Floor must be >= 1');
  if (floor < 1) return BigNum.fromInt(100);
  var hp =
      BigNum.fromInt(100) *
      BigNum.powBase(1.14, floor) *
      BigNum.powBase(floor.toDouble(), 1.25);
  if (floor >= kExponentialScalingFloor) {
    final elapsed = floor - 50;
    final ramp = math.min(elapsed, 10);
    // Sum 1/10, 2/10, ... 10/10, then one full exponent per floor.
    final exponent = ramp * (ramp + 1) / 20 + (elapsed - ramp);
    hp = hp * BigNum.powBase(1.07, exponent);
  }
  return hp;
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

/// EXP required for uncapped Global Character Level to advance from [level] to `level + 1`.
BigNum characterExpRequired(int level) {
  final safeLevel = math.max(1, level);
  return BigNum.powBase(1.07, safeLevel).scale(60.0);
}

/// EXP dropped per kill on [floor]: $50 \times F^{1.35} \times 1.055^{F - 1}$ ($5\times$ for bosses).
BigNum mobExpDrop(int floor, {bool isBoss = false}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  final base =
      BigNum.powBase(f.toDouble(), 1.35) * BigNum.powBase(1.055, f - 1);
  return base.scale(isBoss ? 250.0 : 50.0);
}

/// Active Path level scaling for dedicated material drops: $1 + 0.05 \times (L - 1)$.
///
/// Scales from `1.00x` at Lv. 1 to `5.95x` at Lv. 100 (`specs.md §5.4`).
double classLevelMaterialMultiplier(int pathLevel) {
  final clamped = pathLevel.clamp(1, kMaxPathLevel);
  return 1.0 + 0.05 * (clamped - 1);
}

/// Exponential elastic scaling factor starting at Floor 51 (`1.045^(F - 50)`).
///
/// Uses normalized [BigNum.powBase] to prevent floating-point overflow or
/// precision degradation even at Floors 500+.
BigNum exponentialFloorBoost(int floor) {
  if (floor < kExponentialScalingFloor) return BigNum.one;
  return BigNum.powBase(1.045, floor - (kExponentialScalingFloor - 1));
}

/// Boss Seals awarded for defeating a floor boss (scales exponentially at F51+).
int bossSealDrop(int floor) {
  if (floor < kExponentialScalingFloor) return 1;
  final boosted = BigNum.powBase(
    1.03,
    floor - (kExponentialScalingFloor - 1),
  ).floor().toDouble();
  return boosted >= 500000 ? 500000 : math.max(1, boosted.round());
}

/// Material dropped per kill on [floor].
///
/// - Floors 1–50: $\max(5, \lfloor 5 \times F^{1.15} \rfloor) \times \text{mult}$.
/// - Floors 51+: smooth elastic exponential scaling anchored at F=50:
///   $\lfloor (5 \times 50^{1.15}) \times 1.045^{F - 50} \times (1 + L / 100) \rfloor \times \text{mult}$.
BigNum floorMaterialDrop(
  int floor, {
  bool isBoss = false,
  double materialMultiplier = 1.0,
  int activePathLevel = 1,
}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  final bossFactor = isBoss ? 5.0 : 1.0;
  final safeMult = materialMultiplier.isFinite && materialMultiplier > 0.0
      ? materialMultiplier
      : 1.0;

  if (f < kExponentialScalingFloor) {
    final base = BigNum.powBase(f.toDouble(), 1.15).scale(5.0).floor();
    final minBase = BigNum.fromInt(5);
    final clampedBase = base < minBase ? minBase : base;
    final scaled = clampedBase.scale(safeMult * bossFactor);
    return scaled < BigNum.one ? BigNum.one : scaled;
  }

  final anchor50 = BigNum.powBase(50.0, 1.15).scale(5.0);
  final pathBoost = 1.0 + activePathLevel.clamp(1, kMaxPathLevel) / 100.0;
  final elastic =
      anchor50 *
      exponentialFloorBoost(f) *
      BigNum.fromDouble(pathBoost * safeMult * bossFactor);
  final floored = elastic.floor();
  return floored < BigNum.one ? BigNum.one : floored;
}

/// Gold dropped per kill on [floor]: $25 \times F^{1.20} \times \text{goldMult}$
/// ($5\times$ for bosses), with exponential scaling starting at Floor 51+.
BigNum goldDrop(int floor, {bool isBoss = false, double goldMultiplier = 1.0}) {
  assert(floor >= 1, 'Floor must be >= 1');
  final f = math.max(1, floor);
  final safeMult = goldMultiplier.isFinite && goldMultiplier > 0.0
      ? goldMultiplier
      : 1.0;
  var amount = BigNum.powBase(
    f.toDouble(),
    1.20,
  ).scale((isBoss ? 125.0 : 25.0) * safeMult);
  if (f >= kExponentialScalingFloor) {
    amount = amount * exponentialFloorBoost(f);
  }
  final floored = amount.floor();
  return floored < BigNum.one ? BigNum.one : floored;
}

/// Material cost for stat upgrade level [statLevel]: $5 \times 1.12^N \times \text{costMultiplier}$.
BigNum statUpgradeCost(int statLevel, {double costMultiplier = 1.0}) {
  assert(statLevel >= 0, 'statLevel must be >= 0');
  final n = math.max(0, statLevel);
  return BigNum.powBase(1.12, n).scale(kBaseCost * costMultiplier);
}

/// Account-wide Global Resonance multiplier: $1.45^M$.
BigNum globalResonance(int masteredPathCount) {
  final m = masteredPathCount.clamp(0, PathId.values.length);
  return BigNum.powBase(1.45, m);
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
