import 'dart:math' as math;

import 'bignum.dart';

/// Strict 60-second timer for every unlimited offline Grand Trial DPS check.
const double kGrandTrialDurationSeconds = 60.0;

/// Fluttering Page alternates barrier state every 5 seconds.
const double kFlutteringPageCycleSeconds = 5.0;

/// The 4 permanent, zero-gate Monolith Grand Trials.
enum GrandTrialId {
  slateOfAsh(
    id: 'trial_slate_of_ash',
    displayName: 'Slate of Ash',
    subtitle: 'Direct strikes -80% · DoT & status ticks 3.0×',
    ruleSummary:
        'Direct physical strikes are dampened by 80%, while burn, corrosion, '
        'and status DoT ticks deal 300% damage. Favors Mage, Alchemist, and '
        'sustained status builds.',
    directDamageMult: 0.20,
    dotDamageMult: 3.0,
    dotImmune: false,
    armorMitigation: 0.0,
    hasAlternatingBarrier: false,
    grantsPullRewards: false,
    titleKey: 'title_trial_ash',
  ),
  carvedGolem(
    id: 'trial_carved_golem',
    displayName: 'Carved Golem',
    subtitle: 'DoT immune · 85% Stone Armor (Pierce & Crit Burst)',
    ruleSummary:
        'Immune to all DoT and status ticks. Encased in 85% stone armor that '
        'must be pierced with armor shred, high flat strike, and critical bursts.',
    directDamageMult: 1.0,
    dotDamageMult: 0.0,
    dotImmune: true,
    armorMitigation: 0.85,
    hasAlternatingBarrier: false,
    grantsPullRewards: false,
    titleKey: 'title_trial_golem',
  ),
  flutteringPage(
    id: 'trial_fluttering_page',
    displayName: 'Fluttering Page',
    subtitle: '5s Alternating Ink Barrier · Burst Cadence Check',
    ruleSummary:
        'Alternates every 5 seconds between Ink Barrier (90% damage reduction) '
        'and Exposed Parchment (2.25× vulnerability). Tests high attack cadence '
        'and burst timing.',
    directDamageMult: 1.0,
    dotDamageMult: 1.0,
    dotImmune: false,
    armorMitigation: 0.0,
    hasAlternatingBarrier: true,
    grantsPullRewards: false,
    titleKey: 'title_trial_page',
  ),
  inkwellVortex(
    id: 'trial_inkwell_vortex',
    displayName: 'Inkwell Vortex',
    subtitle: 'Mastery & Synergy Check · Repeatable Path & Relic Pulls',
    ruleSummary:
        'No damage penalties. Damage scales by +15% per Mastered Path and +20% '
        'per socketed Ultimate. Grants repeatable Oracle Ink (Path pulls) and '
        'Relic Shards (Relic pulls) based on damage dealt.',
    directDamageMult: 1.0,
    dotDamageMult: 1.0,
    dotImmune: false,
    armorMitigation: 0.0,
    hasAlternatingBarrier: false,
    grantsPullRewards: true,
    titleKey: 'title_trial_vortex',
  );

  const GrandTrialId({
    required this.id,
    required this.displayName,
    required this.subtitle,
    required this.ruleSummary,
    required this.directDamageMult,
    required this.dotDamageMult,
    required this.dotImmune,
    required this.armorMitigation,
    required this.hasAlternatingBarrier,
    required this.grantsPullRewards,
    required this.titleKey,
  });

  final String id;
  final String displayName;
  final String subtitle;
  final String ruleSummary;
  final double directDamageMult;
  final double dotDamageMult;
  final bool dotImmune;
  final double armorMitigation;
  final bool hasAlternatingBarrier;
  final bool grantsPullRewards;
  final String titleKey;

  /// Whether the Fluttering Page barrier is currently active at [elapsedSeconds].
  bool isBarrierActiveAt(double elapsedSeconds) {
    if (!hasAlternatingBarrier) return false;
    final phase = (elapsedSeconds / kFlutteringPageCycleSeconds).floor();
    // Phase 0 (0-5s): Exposed, Phase 1 (5-10s): Barrier, alternating every 5s.
    return phase.isOdd;
  }
}

GrandTrialId? grandTrialIdFromString(String? id) {
  if (id == null) return null;
  for (final trial in GrandTrialId.values) {
    if (trial.id == id || trial.name == id) return trial;
  }
  return null;
}

/// One-time milestone damage bracket for an infinite-HP 60s Grand Trial.
class GrandTrialBracket {
  const GrandTrialBracket({
    required this.tier,
    required this.label,
    required this.damageExponent,
    required this.oracleInkReward,
    required this.bossSealsReward,
  });

  final int tier;
  final String label;
  final int damageExponent;
  final int oracleInkReward;
  final int bossSealsReward;

  BigNum get damageThreshold => BigNum.normalize(1.0, damageExponent);
}

const List<GrandTrialBracket> kGrandTrialBrackets = <GrandTrialBracket>[
  GrandTrialBracket(
    tier: 1,
    label: 'I · Ink Initiate',
    damageExponent: 4,
    oracleInkReward: 150,
    bossSealsReward: 2,
  ),
  GrandTrialBracket(
    tier: 2,
    label: 'II · Brush Adept',
    damageExponent: 6,
    oracleInkReward: 250,
    bossSealsReward: 4,
  ),
  GrandTrialBracket(
    tier: 3,
    label: 'III · Parchment Cutter',
    damageExponent: 8,
    oracleInkReward: 400,
    bossSealsReward: 8,
  ),
  GrandTrialBracket(
    tier: 4,
    label: 'IV · Seal Breaker',
    damageExponent: 11,
    oracleInkReward: 600,
    bossSealsReward: 15,
  ),
  GrandTrialBracket(
    tier: 5,
    label: 'V · Monolith Cleaver',
    damageExponent: 14,
    oracleInkReward: 900,
    bossSealsReward: 25,
  ),
  GrandTrialBracket(
    tier: 6,
    label: 'VI · Sumi Sovereign',
    damageExponent: 18,
    oracleInkReward: 1400,
    bossSealsReward: 40,
  ),
  GrandTrialBracket(
    tier: 7,
    label: 'VII · Ink Abyssal',
    damageExponent: 23,
    oracleInkReward: 2200,
    bossSealsReward: 65,
  ),
  GrandTrialBracket(
    tier: 8,
    label: 'VIII · Mythic Archivist',
    damageExponent: 29,
    oracleInkReward: 3500,
    bossSealsReward: 100,
  ),
  GrandTrialBracket(
    tier: 9,
    label: 'IX · Eternal Calligrapher',
    damageExponent: 36,
    oracleInkReward: 5000,
    bossSealsReward: 150,
  ),
  GrandTrialBracket(
    tier: 10,
    label: 'X · ÁSPILOS Apex',
    damageExponent: 45,
    oracleInkReward: 8000,
    bossSealsReward: 250,
  ),
];

/// Returns the bracket definition for any uncapped [tier] (`>= 1`).
///
/// Tiers 1..10 use named presets; Tier 11+ continues endlessly by scaling
/// the damage exponent by +10 per tier (`1e55, 1e65, 1e75, ...`).
GrandTrialBracket grandTrialBracketForTier(int tier) {
  final safeTier = math.max(1, tier);
  if (safeTier <= kGrandTrialBrackets.length) {
    return kGrandTrialBrackets[safeTier - 1];
  }
  final extra = safeTier - kGrandTrialBrackets.length;
  return GrandTrialBracket(
    tier: safeTier,
    label: 'Tier $safeTier · Endless Apex',
    damageExponent: 45 + extra * 10,
    oracleInkReward: 8000 + extra * 2000,
    bossSealsReward: 250 + extra * 75,
  );
}

/// Returns the highest uncapped bracket tier reached (`>= 0`) for [totalDamage].
int grandTrialTierForDamage(BigNum totalDamage) {
  if (totalDamage.isZero) return 0;
  var highest = 0;
  for (final bracket in kGrandTrialBrackets) {
    if (totalDamage >= bracket.damageThreshold) {
      highest = bracket.tier;
    } else {
      return highest;
    }
  }
  // Beyond Tier 10 (1e45): every +10 orders of magnitude grants another endless tier.
  if (totalDamage.exponent >= 45) {
    final extraTiers = (totalDamage.exponent - 45) ~/ 10;
    if (extraTiers > 0) {
      highest = kGrandTrialBrackets.length + extraTiers;
    }
  }
  return highest;
}

/// Persisted progression record for a single Grand Trial.
class GrandTrialRecordState {
  const GrandTrialRecordState({
    required this.trialId,
    this.highestTierCleared = 0,
    this.bestDamage = BigNum.zero,
    this.fastestClearSeconds,
    this.firstClearedAt,
  });

  final GrandTrialId trialId;
  final int highestTierCleared;
  final BigNum bestDamage;
  final double? fastestClearSeconds;
  final DateTime? firstClearedAt;

  GrandTrialRecordState copyWith({
    int? highestTierCleared,
    BigNum? bestDamage,
    double? fastestClearSeconds,
    DateTime? firstClearedAt,
  }) {
    return GrandTrialRecordState(
      trialId: trialId,
      highestTierCleared: highestTierCleared ?? this.highestTierCleared,
      bestDamage: bestDamage ?? this.bestDamage,
      fastestClearSeconds: fastestClearSeconds ?? this.fastestClearSeconds,
      firstClearedAt: firstClearedAt ?? this.firstClearedAt,
    );
  }
}

/// Result summary emitted when a 60s Grand Trial run finishes or is abandoned.
class GrandTrialRunResult {
  const GrandTrialRunResult({
    required this.trialId,
    required this.totalDamage,
    required this.averageDps,
    required this.tierReached,
    required this.newPersonalBest,
    required this.gainedMaterials,
    required this.gainedGold,
    required this.gainedInkDust,
    required this.gainedReforgeStones,
    required this.gainedOracleInk,
    required this.gainedBossSeals,
    required this.newlyClearedTiers,
    this.gainedRelicShards = 0,
    this.wasAbandoned = false,
  });

  final GrandTrialId trialId;
  final BigNum totalDamage;
  final BigNum averageDps;
  final int tierReached;
  final bool newPersonalBest;
  final BigNum gainedMaterials;
  final BigNum gainedGold;
  final BigNum gainedInkDust;
  final int gainedReforgeStones;
  final int gainedOracleInk;
  final int gainedRelicShards;
  final int gainedBossSeals;
  final int newlyClearedTiers;
  final bool wasAbandoned;
}

/// Live state for an in-progress 60s Grand Trial DPS check.
class ActiveGrandTrialState {
  const ActiveGrandTrialState({
    required this.trialId,
    required this.timeRemaining,
    required this.elapsedSeconds,
    required this.totalDamageDealt,
  });

  factory ActiveGrandTrialState.start(GrandTrialId trialId) {
    return ActiveGrandTrialState(
      trialId: trialId,
      timeRemaining: kGrandTrialDurationSeconds,
      elapsedSeconds: 0.0,
      totalDamageDealt: BigNum.zero,
    );
  }

  final GrandTrialId trialId;
  final double timeRemaining;
  final double elapsedSeconds;
  final BigNum totalDamageDealt;

  bool get isBarrierActive => trialId.isBarrierActiveAt(elapsedSeconds);

  double get cycleTimeRemaining {
    if (!trialId.hasAlternatingBarrier) return 0.0;
    final mod = elapsedSeconds % kFlutteringPageCycleSeconds;
    return (kFlutteringPageCycleSeconds - mod).clamp(
      0.0,
      kFlutteringPageCycleSeconds,
    );
  }

  BigNum get currentAverageDps {
    if (elapsedSeconds <= 0.05) return BigNum.zero;
    return totalDamageDealt.scale(1.0 / elapsedSeconds);
  }

  ActiveGrandTrialState copyWith({
    double? timeRemaining,
    double? elapsedSeconds,
    BigNum? totalDamageDealt,
  }) {
    return ActiveGrandTrialState(
      trialId: trialId,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      totalDamageDealt: totalDamageDealt ?? this.totalDamageDealt,
    );
  }
}

/// Computes repeatable + one-time milestone rewards for a completed or abandoned trial run.
GrandTrialRunResult computeGrandTrialRewards({
  required GrandTrialId trialId,
  required BigNum totalDamage,
  required int previousHighestTier,
  required BigNum previousBestDamage,
  required int highestFloor,
  required double materialMultiplier,
  required double goldMultiplier,
  double elapsedSeconds = kGrandTrialDurationSeconds,
  bool wasAbandoned = false,
}) {
  final tierReached = grandTrialTierForDamage(totalDamage);
  final newBest = totalDamage > previousBestDamage;

  // Repeatable rewards scale with log10(damage) + floor baseline so every run
  // feels rewarding without breaking the main progression economy.
  final logDmg = totalDamage.isZero
      ? 0.0
      : math.max(
          0.0,
          totalDamage.exponent + math.log(totalDamage.mantissa) / math.ln10,
        );
  final dmgFactor = math.max(1.0, math.pow(1.38, logDmg).toDouble());
  final floorScale = math.max(1, highestFloor);

  final matBase =
      BigNum.powBase(1.05, math.max(0, floorScale - 50)) *
      BigNum.fromDouble(15.0 * floorScale) *
      BigNum.fromDouble(math.min(1e12, dmgFactor));
  final gainedMaterials = totalDamage.isZero
      ? BigNum.zero
      : matBase.scale(materialMultiplier).floor();

  final goldBase =
      BigNum.powBase(1.05, math.max(0, floorScale - 50)) *
      BigNum.fromDouble(60.0 * floorScale) *
      BigNum.fromDouble(math.min(1e12, dmgFactor));
  final gainedGold = totalDamage.isZero
      ? BigNum.zero
      : goldBase.scale(goldMultiplier).floor();

  final gainedInkDust = totalDamage.isZero
      ? BigNum.zero
      : BigNum.fromDouble(25.0 * (1.0 + logDmg * 2.5) * (1 + tierReached))
            .floor();

  final gainedReforgeStones = totalDamage.isZero
      ? 0
      : math.max(1, tierReached * 2 + (logDmg ~/ 5));

  var gainedOracleInk = 0;
  var gainedRelicShards = 0;
  var gainedBossSeals = 0;
  var newlyCleared = 0;

  if (trialId.grantsPullRewards && !totalDamage.isZero) {
    gainedOracleInk += math.max(
      100,
      ((1.0 + logDmg * 1.5) * (1 + tierReached) * 50.0).round(),
    );
    gainedRelicShards += math.max(
      25,
      ((1.0 + logDmg * 1.2) * (1 + tierReached) * 15.0).round(),
    );
  }

  if (tierReached > previousHighestTier) {
    for (var t = previousHighestTier + 1; t <= tierReached; t++) {
      final bracket = grandTrialBracketForTier(t);
      gainedOracleInk += bracket.oracleInkReward;
      gainedBossSeals += bracket.bossSealsReward;
      newlyCleared += 1;
    }
  }

  final safeElapsed = math.max(0.05, elapsedSeconds);

  return GrandTrialRunResult(
    trialId: trialId,
    totalDamage: totalDamage,
    averageDps: totalDamage.scale(1.0 / safeElapsed),
    tierReached: tierReached,
    newPersonalBest: newBest,
    gainedMaterials: gainedMaterials,
    gainedGold: gainedGold,
    gainedInkDust: gainedInkDust,
    gainedReforgeStones: gainedReforgeStones,
    gainedOracleInk: gainedOracleInk,
    gainedRelicShards: gainedRelicShards,
    gainedBossSeals: gainedBossSeals,
    newlyClearedTiers: newlyCleared,
    wasAbandoned: wasAbandoned,
  );
}
