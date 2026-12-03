import 'dart:math' as math;

import 'artifact.dart';
import 'bignum.dart';
import 'formulas.dart' as formulas;
import 'path_id.dart';

const double kBaseArtifactDropChance = 0.05;
const double kPathLevelUpStrikeBonus = 3.0;
const double kPathLevelUpApsBonus = 0.005;
const double kPathLevelUpCritChanceBonus = 0.0005;
const double kPathLevelUpCritMultBonus = 0.01;

/// Universal base stats purchasable with Gold (`specs.md §5.10`).
enum BaseStatType {
  strike(
    id: 'strike',
    displayName: 'Base Strike',
    maxLevel: null,
    baseCost: 10.0,
    costGrowth: 1.15,
    bonusPerLevel: 5.0,
  ),
  attackSpeed(
    id: 'attack_speed',
    displayName: 'Attack Speed',
    maxLevel: 100,
    baseCost: 25.0,
    costGrowth: 1.22,
    bonusPerLevel: 0.02,
  ),
  critChance(
    id: 'crit_chance',
    displayName: 'Crit Chance',
    maxLevel: 50,
    baseCost: 40.0,
    costGrowth: 1.25,
    bonusPerLevel: 0.01,
  ),
  critMultiplier(
    id: 'crit_multiplier',
    displayName: 'Crit Multiplier',
    maxLevel: 100,
    baseCost: 30.0,
    costGrowth: 1.20,
    bonusPerLevel: 0.05,
  ),
  goldGain(
    id: 'gold_gain',
    displayName: 'Gold Gain',
    maxLevel: null,
    baseCost: 15.0,
    costGrowth: 1.18,
    bonusPerLevel: 0.10,
  );

  const BaseStatType({
    required this.id,
    required this.displayName,
    required this.maxLevel,
    required this.baseCost,
    required this.costGrowth,
    required this.bonusPerLevel,
  });

  final String id;
  final String displayName;
  final int? maxLevel;
  final double baseCost;
  final double costGrowth;
  final double bonusPerLevel;

  /// Gold cost to upgrade from [level] to `level + 1`.
  ///
  /// Returns [BigNum.zero] when [maxLevel] is reached.
  BigNum costForLevel(int level) {
    final cap = maxLevel;
    if (cap != null && level >= cap) {
      return BigNum.zero;
    }
    final safeLevel = math.max(0, level);
    final cost = BigNum.powBase(costGrowth, safeLevel).scale(baseCost).floor();
    return cost < BigNum.one ? BigNum.one : cost;
  }

  /// Total cumulative bonus granted at [level].
  double bonusAtLevel(int level) {
    final safeLevel = math.max(0, level);
    final cap = maxLevel;
    final effective = cap == null ? safeLevel : math.min(safeLevel, cap);
    return effective * bonusPerLevel;
  }
}

BaseStatType? baseStatTypeFromString(String? id) {
  if (id == null) return null;
  for (final value in BaseStatType.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// Permanent account shrines unlocked & leveled with Boss Seals (`specs.md §5.10`).
enum ShrineType {
  artifactDrop(
    id: 'artifact_drop',
    displayName: 'Artifact Drop Rate',
    maxLevel: 20,
    baseSealCost: 2,
    sealCostStep: 2,
    bonusPerLevel: 0.01,
  ),
  bossTimer(
    id: 'boss_timer',
    displayName: 'Boss Timer',
    maxLevel: 15,
    baseSealCost: 2,
    sealCostStep: 2,
    bonusPerLevel: 1.0,
  ),
  offlineCap(
    id: 'offline_cap',
    displayName: 'Offline Cap',
    maxLevel: 12,
    baseSealCost: 3,
    sealCostStep: 2,
    bonusPerLevel: 3600.0,
  ),
  goldMultiplier(
    id: 'gold_multiplier',
    displayName: 'Gold Multiplier',
    maxLevel: 20,
    baseSealCost: 1,
    sealCostStep: 2,
    bonusPerLevel: 0.15,
  ),
  salvageYield(
    id: 'salvage_yield',
    displayName: 'Salvage Yield',
    maxLevel: 20,
    baseSealCost: 1,
    sealCostStep: 2,
    bonusPerLevel: 0.05,
  );

  const ShrineType({
    required this.id,
    required this.displayName,
    required this.maxLevel,
    required this.baseSealCost,
    required this.sealCostStep,
    required this.bonusPerLevel,
  });

  final String id;
  final String displayName;
  final int maxLevel;
  final int baseSealCost;
  final int sealCostStep;
  final double bonusPerLevel;

  /// Boss Seal cost to upgrade from [level] to `level + 1`.
  ///
  /// Returns `0` once [maxLevel] is reached.
  int sealCostForLevel(int level) {
    if (level >= maxLevel) return 0;
    final safeLevel = math.max(0, level);
    return baseSealCost + safeLevel * sealCostStep;
  }

  /// Total cumulative bonus granted at [level] (clamped to `0..maxLevel`).
  double bonusAtLevel(int level) {
    final effective = level.clamp(0, maxLevel);
    return effective * bonusPerLevel;
  }
}

ShrineType? shrineTypeFromString(String? id) {
  if (id == null) return null;
  for (final value in ShrineType.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// Aggregated combat and economy stat snapshot combining all v2 progression layers.
class PlayerStatSummary {
  const PlayerStatSummary({
    required this.totalPathLevelUps,
    required this.pathLevelUpStrikeBonus,
    required this.pathLevelUpApsBonus,
    required this.pathLevelUpCritChanceBonus,
    required this.pathLevelUpCritMultBonus,
    required this.totalFlatStrike,
    required this.strikePercentBonus,
    required this.attackSpeed,
    required this.critChance,
    required this.critMultiplier,
    required this.bossDamageMult,
    required this.goldMultiplier,
    required this.classLevelMaterialMult,
    required this.materialMultiplier,
    required this.artifactDropChance,
    required this.bossTimerSeconds,
    required this.offlineCapSeconds,
    required this.salvageYieldMultiplier,
    required this.globalResonance,
    required this.effectiveDps,
    required this.activeSetBonuses,
  });

  final int totalPathLevelUps;
  final double pathLevelUpStrikeBonus;
  final double pathLevelUpApsBonus;
  final double pathLevelUpCritChanceBonus;
  final double pathLevelUpCritMultBonus;
  final BigNum totalFlatStrike;
  final double strikePercentBonus;
  final double attackSpeed;
  final double critChance;
  final double critMultiplier;
  final double bossDamageMult;
  final double goldMultiplier;
  final double classLevelMaterialMult;
  final double materialMultiplier;
  final double artifactDropChance;
  final double bossTimerSeconds;
  final int offlineCapSeconds;
  final double salvageYieldMultiplier;
  final BigNum globalResonance;
  final BigNum effectiveDps;
  final List<ActiveSetBonus> activeSetBonuses;

  /// Computes a full stat snapshot from Path level-up growth, Gold base upgrades,
  /// Boss Seal shrines, equipped 5-piece class artifacts, active 2pc/4pc sets,
  /// unique effects, Path Mastery count `M`, and active Path/Ultimates.
  factory PlayerStatSummary.compute({
    int totalPathLevelUps = 0,
    Map<BaseStatType, int> baseStatLevels = const <BaseStatType, int>{},
    Map<ShrineType, int> shrineLevels = const <ShrineType, int>{},
    Map<ArtifactSlot, ArtifactItem?> equippedArtifacts =
        const <ArtifactSlot, ArtifactItem?>{},
    int masteredCount = 0,
    PathId activePath = PathId.warrior,
    int activePathLevel = 1,
    int activePathStatLevel = 0,
    Set<PathId> equippedUltimates = const <PathId>{},
  }) {
    final safeM = masteredCount.clamp(0, PathId.values.length);
    final safePathStatLevel = math.max(0, activePathStatLevel);
    final safeLevelUps = math.max(0, totalPathLevelUps);

    final lvlUpStrike = safeLevelUps * kPathLevelUpStrikeBonus;
    final lvlUpAps = safeLevelUps * kPathLevelUpApsBonus;
    final lvlUpCritChance = safeLevelUps * kPathLevelUpCritChanceBonus;
    final lvlUpCritMult = safeLevelUps * kPathLevelUpCritMultBonus;

    var flatStrike = BigNum.fromDouble(
      formulas.kBaseStrike +
          lvlUpStrike +
          BaseStatType.strike.bonusAtLevel(
            baseStatLevels[BaseStatType.strike] ?? 0,
          ),
    );
    if (activePath == PathId.warrior && safePathStatLevel > 0) {
      flatStrike =
          flatStrike +
          (BigNum.powBase(1.04, safePathStatLevel) - BigNum.one).scale(200.0);
    }

    var strikePercentBonus = 0.0;
    var apsBonus =
        lvlUpAps +
        BaseStatType.attackSpeed.bonusAtLevel(
          baseStatLevels[BaseStatType.attackSpeed] ?? 0,
        );
    var critChanceRaw =
        formulas.kBaseCritChance +
        lvlUpCritChance +
        BaseStatType.critChance.bonusAtLevel(
          baseStatLevels[BaseStatType.critChance] ?? 0,
        );
    var critMultiplierRaw =
        formulas.kBaseCritMult +
        lvlUpCritMult +
        BaseStatType.critMultiplier.bonusAtLevel(
          baseStatLevels[BaseStatType.critMultiplier] ?? 0,
        );
    if (activePath == PathId.rogue) {
      critMultiplierRaw += 0.15 * safePathStatLevel;
    }

    var bossDamageBonus = 0.0;
    var goldBonus =
        BaseStatType.goldGain.bonusAtLevel(
          baseStatLevels[BaseStatType.goldGain] ?? 0,
        ) +
        ShrineType.goldMultiplier.bonusAtLevel(
          shrineLevels[ShrineType.goldMultiplier] ?? 0,
        );
    var materialBonus =
        (activePath == PathId.blacksmith ? 0.04 * safePathStatLevel : 0.0) +
        (equippedUltimates.contains(PathId.blacksmith) ? 0.35 : 0.0);
    var artifactDropRaw =
        kBaseArtifactDropChance +
        ShrineType.artifactDrop.bonusAtLevel(
          shrineLevels[ShrineType.artifactDrop] ?? 0,
        );

    void applyRoll(ArtifactStatType type, double value) {
      switch (type) {
        case ArtifactStatType.flatStrike:
          flatStrike = flatStrike + BigNum.fromDouble(value);
        case ArtifactStatType.strikePercent:
          strikePercentBonus += value / 100.0;
        case ArtifactStatType.attackSpeedPercent:
          apsBonus += value / 100.0;
        case ArtifactStatType.critChancePercent:
          critChanceRaw += value / 100.0;
        case ArtifactStatType.critMultiplierPercent:
          critMultiplierRaw += value / 100.0;
        case ArtifactStatType.bossDamagePercent:
          bossDamageBonus += value / 100.0;
        case ArtifactStatType.goldPercent:
          goldBonus += value / 100.0;
        case ArtifactStatType.materialDropPercent:
          materialBonus += value / 100.0;
        case ArtifactStatType.artifactDropPercent:
          artifactDropRaw += value / 100.0;
      }
    }

    for (final slot in ArtifactSlot.values) {
      final item = equippedArtifacts[slot];
      if (item == null || item.setPath != activePath) continue;

      applyRoll(item.mainStat.type, item.effectiveMainValue);
      for (final sub in item.substats) {
        applyRoll(sub.type, sub.value);
      }

      final unique = item.uniqueEffect;
      if (unique != null && item.rarity.hasUniqueEffect) {
        final ub = unique.bonusesForRarity(item.rarity, masteredCount: safeM);
        if (ub.flatStrike > 0.0) {
          applyRoll(ArtifactStatType.flatStrike, ub.flatStrike);
        }
        if (ub.strikePercent > 0.0) {
          applyRoll(ArtifactStatType.strikePercent, ub.strikePercent);
        }
        if (ub.attackSpeedPercent > 0.0) {
          applyRoll(ArtifactStatType.attackSpeedPercent, ub.attackSpeedPercent);
        }
        if (ub.critChancePercent > 0.0) {
          applyRoll(ArtifactStatType.critChancePercent, ub.critChancePercent);
        }
        if (ub.critMultiplierPercent > 0.0) {
          applyRoll(
            ArtifactStatType.critMultiplierPercent,
            ub.critMultiplierPercent,
          );
        }
        if (ub.bossDamagePercent > 0.0) {
          applyRoll(ArtifactStatType.bossDamagePercent, ub.bossDamagePercent);
        }
        if (ub.goldPercent > 0.0) {
          applyRoll(ArtifactStatType.goldPercent, ub.goldPercent);
        }
        if (ub.materialDropPercent > 0.0) {
          applyRoll(
            ArtifactStatType.materialDropPercent,
            ub.materialDropPercent,
          );
        }
        if (ub.artifactDropPercent > 0.0) {
          applyRoll(
            ArtifactStatType.artifactDropPercent,
            ub.artifactDropPercent,
          );
        }
      }
    }

    final activeSetBonuses = computeActiveSetBonuses(
      equippedArtifacts,
      activePath: activePath,
    );
    for (final setBonus in activeSetBonuses) {
      switch (setBonus.pathId) {
        case PathId.warrior:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.25;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.40;
            critMultiplierRaw += 0.15;
          }
        case PathId.mage:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.20;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.35;
            materialBonus += 0.20;
          }
        case PathId.rogue:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.06;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.45;
            apsBonus += 0.15;
          }
        case PathId.scribe:
          if (setBonus.hasTwoPiece) materialBonus += 0.25;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.30;
            bossDamageBonus += 0.30;
          }
        case PathId.cook:
          if (setBonus.hasTwoPiece) apsBonus += 0.15;
          if (setBonus.hasFourPiece) {
            apsBonus += 0.25;
            goldBonus += 0.30;
          }
        case PathId.blacksmith:
          if (setBonus.hasTwoPiece) goldBonus += 0.30;
          if (setBonus.hasFourPiece) {
            materialBonus += 0.40;
            strikePercentBonus += 0.25;
          }
      }
    }

    final attackSpeed =
        math.max(0.1, formulas.kBaseAps + apsBonus) *
        (activePath == PathId.rogue ? 1.4 : 1.0);
    final critChance = critChanceRaw.clamp(0.0, 1.0);
    final critMultiplier = math.max(1.0, critMultiplierRaw);
    final bossDamageMult = math.max(1.0, 1.0 + bossDamageBonus);
    final goldMultiplier = math.max(1.0, 1.0 + goldBonus);
    final classLevelMaterialMult = formulas.classLevelMaterialMultiplier(
      activePathLevel,
    );
    final materialMultiplier =
        math.max(1.0, 1.0 + materialBonus) * classLevelMaterialMult;
    final artifactDropChance = artifactDropRaw.clamp(0.0, 1.0);

    final bossTimerSeconds =
        formulas.kBossTimerSeconds +
        ShrineType.bossTimer.bonusAtLevel(
          shrineLevels[ShrineType.bossTimer] ?? 0,
        );
    final offlineCapSeconds =
        formulas.kMaxOfflineSeconds +
        ShrineType.offlineCap
            .bonusAtLevel(shrineLevels[ShrineType.offlineCap] ?? 0)
            .round();
    final salvageYieldMultiplier =
        1.0 +
        ShrineType.salvageYield.bonusAtLevel(
          shrineLevels[ShrineType.salvageYield] ?? 0,
        );

    final resonance = formulas.globalResonance(safeM);
    final scaledStrike = flatStrike.scale(1.0 + strikePercentBonus);

    final normalCritEv = (1.0 - critChance) + critChance * critMultiplier;
    final critEv = equippedUltimates.contains(PathId.rogue)
        ? (4.0 * normalCritEv + 4.0 * critMultiplier) / 5.0
        : normalCritEv;
    final directDps = (scaledStrike * resonance).scale(attackSpeed * critEv);

    final BigNum dotDps;
    if (activePath == PathId.mage) {
      final dotRate = 1.0 + 0.15 * safePathStatLevel;
      dotDps = (scaledStrike * resonance).scale(dotRate);
    } else if (equippedUltimates.contains(PathId.mage)) {
      dotDps = (scaledStrike * resonance).scale(0.10);
    } else {
      dotDps = BigNum.zero;
    }

    return PlayerStatSummary(
      totalPathLevelUps: safeLevelUps,
      pathLevelUpStrikeBonus: lvlUpStrike,
      pathLevelUpApsBonus: lvlUpAps,
      pathLevelUpCritChanceBonus: lvlUpCritChance,
      pathLevelUpCritMultBonus: lvlUpCritMult,
      totalFlatStrike: flatStrike,
      strikePercentBonus: strikePercentBonus,
      attackSpeed: attackSpeed,
      critChance: critChance,
      critMultiplier: critMultiplier,
      bossDamageMult: bossDamageMult,
      goldMultiplier: goldMultiplier,
      classLevelMaterialMult: classLevelMaterialMult,
      materialMultiplier: materialMultiplier,
      artifactDropChance: artifactDropChance,
      bossTimerSeconds: bossTimerSeconds,
      offlineCapSeconds: offlineCapSeconds,
      salvageYieldMultiplier: salvageYieldMultiplier,
      globalResonance: resonance,
      effectiveDps: directDps + dotDps,
      activeSetBonuses: activeSetBonuses,
    );
  }
}
