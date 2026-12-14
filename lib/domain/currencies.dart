import 'dart:math' as math;

import 'artifact.dart';
import 'bignum.dart';
import 'formulas.dart' as formulas;
import 'gacha.dart';
import 'path_id.dart';
import 'scribe_profile.dart';

const double kBaseArtifactDropChance = 0.12;
const double kPathLevelUpStrikeBonus = 15.0;
const double kPathLevelUpStrikePercentBonus = 0.05;
const double kPathLevelUpApsBonus = 0.015;
const double kPathLevelUpCritChanceBonus = 0.0025;
const double kPathLevelUpCritMultBonus = 0.05;
const double kArtifactStatScaleBoost = 2.5;

/// Exponential flat Strike bonus granted by Global Character Level-Ups.
BigNum characterLevelStrikeBonus(int levelUps) {
  final n = math.max(0, levelUps);
  if (n == 0) return BigNum.zero;
  return (BigNum.powBase(1.08, n) - BigNum.one).scale(80.0) +
      BigNum.fromDouble(kPathLevelUpStrikeBonus * n);
}

/// Account-wide power multiplier granted by Global Character Level-Ups.
BigNum characterLevelPowerMultiplier(int levelUps) {
  final n = math.max(0, levelUps);
  if (n == 0) return BigNum.one;
  return BigNum.powBase(1.025, n);
}

/// Universal base stats purchasable with Gold (`specs.md §5.10`).
enum BaseStatType {
  strike(
    id: 'strike',
    displayName: 'Base Strike',
    maxLevel: null,
    baseCost: 10.0,
    costGrowth: 1.15,
    bonusPerLevel: 25.0,
  ),
  attackSpeed(
    id: 'attack_speed',
    displayName: 'Attack Speed',
    maxLevel: 100,
    baseCost: 25.0,
    costGrowth: 1.22,
    bonusPerLevel: 0.05,
  ),
  critChance(
    id: 'crit_chance',
    displayName: 'Crit Chance',
    maxLevel: 50,
    baseCost: 40.0,
    costGrowth: 1.25,
    bonusPerLevel: 0.02,
  ),
  critMultiplier(
    id: 'crit_multiplier',
    displayName: 'Crit Multiplier',
    maxLevel: 100,
    baseCost: 30.0,
    costGrowth: 1.20,
    bonusPerLevel: 0.15,
  ),
  goldGain(
    id: 'gold_gain',
    displayName: 'Gold Gain',
    maxLevel: null,
    baseCost: 15.0,
    costGrowth: 1.18,
    bonusPerLevel: 0.25,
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

  /// Exponential BigNum bonus for [BaseStatType.strike] (or exact bonus for others).
  BigNum bigBonusAtLevel(int level) {
    final safeLevel = math.max(0, level);
    final cap = maxLevel;
    final effective = cap == null ? safeLevel : math.min(safeLevel, cap);
    if (effective == 0) return BigNum.zero;
    if (this == BaseStatType.strike) {
      return (BigNum.powBase(1.09, effective) - BigNum.one).scale(120.0) +
          BigNum.fromDouble(effective * bonusPerLevel);
    }
    return BigNum.fromDouble(bonusAtLevel(effective));
  }

  /// Total cumulative bonus granted at [level].
  double bonusAtLevel(int level) {
    final safeLevel = math.max(0, level);
    final cap = maxLevel;
    final effective = cap == null ? safeLevel : math.min(safeLevel, cap);
    if (effective == 0) return 0.0;
    return switch (this) {
      BaseStatType.strike => bigBonusAtLevel(effective).toDouble(),
      BaseStatType.critMultiplier =>
        effective * bonusPerLevel * (1.0 + effective / 50.0),
      BaseStatType.goldGain =>
        effective * bonusPerLevel * (1.0 + effective / 40.0),
      BaseStatType.attackSpeed ||
      BaseStatType.critChance => effective * bonusPerLevel,
    };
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
    maxLevel: 50,
    baseSealCost: 2,
    sealCostStep: 2,
    bonusPerLevel: 0.02,
  ),
  bossTimer(
    id: 'boss_timer',
    displayName: 'Boss Timer',
    maxLevel: 40,
    baseSealCost: 2,
    sealCostStep: 2,
    bonusPerLevel: 2.0,
  ),
  offlineCap(
    id: 'offline_cap',
    displayName: 'Offline Cap',
    maxLevel: 36,
    baseSealCost: 3,
    sealCostStep: 2,
    bonusPerLevel: 3600.0,
  ),
  goldMultiplier(
    id: 'gold_multiplier',
    displayName: 'Gold Multiplier',
    maxLevel: 100,
    baseSealCost: 1,
    sealCostStep: 2,
    bonusPerLevel: 0.35,
  ),
  salvageYield(
    id: 'salvage_yield',
    displayName: 'Salvage Yield',
    maxLevel: 100,
    baseSealCost: 1,
    sealCostStep: 2,
    bonusPerLevel: 0.15,
  ),
  strikeAmplifier(
    id: 'strike_amplifier',
    displayName: 'Strike Amplifier',
    maxLevel: 100,
    baseSealCost: 3,
    sealCostStep: 3,
    bonusPerLevel: 0.25,
  ),
  bossSlayer(
    id: 'boss_slayer',
    displayName: 'Boss Slayer',
    maxLevel: 100,
    baseSealCost: 3,
    sealCostStep: 3,
    bonusPerLevel: 0.20,
  ),
  critPower(
    id: 'crit_power',
    displayName: 'Crit Mastery',
    maxLevel: 100,
    baseSealCost: 4,
    sealCostStep: 3,
    bonusPerLevel: 0.25,
  ),
  materialHarvest(
    id: 'material_harvest',
    displayName: 'Material Harvest',
    maxLevel: 100,
    baseSealCost: 2,
    sealCostStep: 2,
    bonusPerLevel: 0.20,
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
    this.pathLevelUpStrikePercentBonus = 0.0,
    this.characterPowerMultiplier = BigNum.one,
    this.superCritChance = 0.0,
    this.echoStrikeChance = 0.0,
    this.corrosionDamageMult = 1.0,
    this.skillCooldownMult = 1.0,
  });

  final int totalPathLevelUps;
  final BigNum pathLevelUpStrikeBonus;
  final double pathLevelUpStrikePercentBonus;
  final BigNum characterPowerMultiplier;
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
  final double superCritChance;
  final double echoStrikeChance;
  final double corrosionDamageMult;
  final double skillCooldownMult;

  /// Computes a full stat snapshot from Global Character Level, Gold base upgrades,
  /// Boss Seal shrines, equipped 5-piece class artifacts, active 2pc/4pc sets,
  /// unique effects, Path Mastery count `M`, 100% global mastered Specialties,
  /// active class Mastery Skills, and equipped Ultimates.
  factory PlayerStatSummary.compute({
    int characterLevel = 1,
    int totalPathLevelUps = 0,
    Map<BaseStatType, int> baseStatLevels = const <BaseStatType, int>{},
    Map<ShrineType, int> shrineLevels = const <ShrineType, int>{},
    Map<ArtifactSlot, ArtifactItem?> equippedArtifacts =
        const <ArtifactSlot, ArtifactItem?>{},
    int masteredCount = 0,
    PathId activePath = PathId.warrior,
    int activePathLevel = 1,
    int activePathStatLevel = 0,
    Map<PathId, int> masteredStatLevels = const <PathId, int>{},
    Set<PathId> equippedUltimates = const <PathId>{},
    BigNum gold = BigNum.zero,
    int activeConstellationLevel = 0,
    Map<PathId, int> constellations = const <PathId, int>{},
    HankoDoctrine? hankoDoctrine,
    double codexGoldBonus = 0,
    double codexMaterialBonus = 0,
  }) {
    final safeM = masteredCount.clamp(0, PathId.values.length);
    final safePathStatLevel = math.max(0, activePathStatLevel);
    final safeLevelUps = characterLevel > 1
        ? characterLevel - 1
        : math.max(0, totalPathLevelUps);
    final activeC = math.max(
      activeConstellationLevel,
      constellations[activePath] ?? 0,
    );
    final constSpecMult = constellationSpecialtyMultiplier(
      activeC,
      isMythic: activePath.isMythic,
    );
    final constDpsMult = constellationDpsMultiplier(
      activeC,
      isMythic: activePath.isMythic,
    );
    final constSkillMult = constellationSkillMultiplier(
      activeC,
      isMythic: activePath.isMythic,
    );

    double ultMult(PathId path) {
      return constellationUltimateMultiplier(
        constellations[path] ?? 0,
        isMythic: path.isMythic,
      );
    }

    int effectiveSpecialty(PathId path) {
      final mastered = math.max(0, masteredStatLevels[path] ?? 0);
      if (activePath == path) {
        return (math.max(safePathStatLevel, mastered) * constSpecMult).round();
      }
      return mastered;
    }

    final lvlUpStrike = characterLevelStrikeBonus(safeLevelUps);
    final lvlUpStrikePercent = safeLevelUps * kPathLevelUpStrikePercentBonus;
    final charPowerMult = characterLevelPowerMultiplier(safeLevelUps);
    final lvlUpAps = safeLevelUps * kPathLevelUpApsBonus;
    final lvlUpCritChance = safeLevelUps * kPathLevelUpCritChanceBonus;
    final lvlUpCritMult = safeLevelUps * kPathLevelUpCritMultBonus;

    var flatStrike =
        BigNum.fromDouble(formulas.kBaseStrike) +
        lvlUpStrike +
        BaseStatType.strike.bigBonusAtLevel(
          baseStatLevels[BaseStatType.strike] ?? 0,
        );
    final warriorN = effectiveSpecialty(PathId.warrior);
    if (warriorN > 0) {
      flatStrike =
          flatStrike +
          (BigNum.powBase(1.055, warriorN) - BigNum.one).scale(300.0);
    }

    var strikePercentBonus =
        lvlUpStrikePercent +
        ShrineType.strikeAmplifier.bonusAtLevel(
          shrineLevels[ShrineType.strikeAmplifier] ?? 0,
        ) +
        (hankoDoctrine?.strikePercentBonus ?? 0.0);
    var apsBonus =
        lvlUpAps +
        BaseStatType.attackSpeed.bonusAtLevel(
          baseStatLevels[BaseStatType.attackSpeed] ?? 0,
        ) +
        (hankoDoctrine?.apsBonus ?? 0.0);
    var critChanceRaw =
        formulas.kBaseCritChance +
        lvlUpCritChance +
        BaseStatType.critChance.bonusAtLevel(
          baseStatLevels[BaseStatType.critChance] ?? 0,
        ) +
        0.015 * effectiveSpecialty(PathId.archer) +
        (equippedUltimates.contains(PathId.archer)
            ? 0.15 * ultMult(PathId.archer)
            : 0.0) +
        (hankoDoctrine?.critChanceBonus ?? 0.0);
    var critMultiplierRaw =
        formulas.kBaseCritMult +
        lvlUpCritMult +
        BaseStatType.critMultiplier.bonusAtLevel(
          baseStatLevels[BaseStatType.critMultiplier] ?? 0,
        ) +
        ShrineType.critPower.bonusAtLevel(
          shrineLevels[ShrineType.critPower] ?? 0,
        ) +
        0.25 * effectiveSpecialty(PathId.rogue) +
        (hankoDoctrine?.critMultBonus ?? 0.0);

    var bossDamageBonus =
        ShrineType.bossSlayer.bonusAtLevel(
          shrineLevels[ShrineType.bossSlayer] ?? 0,
        ) +
        (hankoDoctrine?.bossDamageBonus ?? 0.0);
    var goldBonus =
        BaseStatType.goldGain.bonusAtLevel(
          baseStatLevels[BaseStatType.goldGain] ?? 0,
        ) +
        ShrineType.goldMultiplier.bonusAtLevel(
          shrineLevels[ShrineType.goldMultiplier] ?? 0,
        ) +
        0.12 * effectiveSpecialty(PathId.merchant) +
        (hankoDoctrine?.goldBonus ?? 0.0) +
        codexGoldBonus;
    var materialBonus =
        0.08 * effectiveSpecialty(PathId.blacksmith) +
        ShrineType.materialHarvest.bonusAtLevel(
          shrineLevels[ShrineType.materialHarvest] ?? 0,
        ) +
        (equippedUltimates.contains(PathId.blacksmith)
            ? 0.35 * ultMult(PathId.blacksmith)
            : 0.0) +
        (hankoDoctrine?.materialDropBonus ?? 0.0) +
        codexMaterialBonus;
    var artifactDropRaw =
        kBaseArtifactDropChance +
        ShrineType.artifactDrop.bonusAtLevel(
          shrineLevels[ShrineType.artifactDrop] ?? 0,
        ) +
        0.005 * effectiveSpecialty(PathId.merchant) +
        (hankoDoctrine?.artifactDropBonus ?? 0.0);

    var echoStrikeChance = (0.02 * effectiveSpecialty(PathId.monk)).clamp(
      0.0,
      0.95,
    );
    var corrosionBonus = (0.035 * effectiveSpecialty(PathId.alchemist)).clamp(
      0.0,
      3.0,
    );
    var skillCdReduction = (0.01 * effectiveSpecialty(PathId.astronomer)).clamp(
      0.0,
      0.50,
    );
    var salvageBonus =
        ShrineType.salvageYield.bonusAtLevel(
          shrineLevels[ShrineType.salvageYield] ?? 0,
        ) +
        (hankoDoctrine?.salvageBonus ?? 0.0);

    // Empowered C2/C6 active skill bonus & C4/C6 socketed ultimate overdrive
    if (constSkillMult > 1.0) {
      strikePercentBonus += (constSkillMult - 1.0) * 0.45;
      apsBonus += (constSkillMult - 1.0) * 0.12;
      critMultiplierRaw += (constSkillMult - 1.0) * 0.40;
    }
    var socketConstellationOverdrive = 1.0;
    for (final ultPath in equippedUltimates) {
      final m = ultMult(ultPath);
      if (m > 1.0) {
        socketConstellationOverdrive *= 1.0 + (m - 1.0) * 0.35;
      }
    }

    // Active class-bound passive Mastery Skills (Lv. 20 / 40 / 60 / 80 / 100)
    switch (activePath) {
      case PathId.warrior:
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.01 * (warriorN ~/ 5);
        }
      case PathId.mage:
        break;
      case PathId.rogue:
        if (activePathLevel >= 80) apsBonus += 0.20;
      case PathId.scribe:
        if (activePathLevel >= 20) strikePercentBonus += 0.10;
        if (activePathLevel >= 80) {
          strikePercentBonus += 0.12 * equippedUltimates.length;
        }
      case PathId.cook:
        break;
      case PathId.blacksmith:
        final equippedCount = equippedArtifacts.values
            .where((e) => e != null && e.setPath == PathId.blacksmith)
            .length;
        if (activePathLevel >= 40 && equippedCount >= 2) {
          strikePercentBonus += 0.10;
        }
        if (activePathLevel >= 80) salvageBonus += 0.20;
        if (activePathLevel >= 100) {
          final totalEnh = equippedArtifacts.values
              .whereType<ArtifactItem>()
              .where((e) => e.setPath == PathId.blacksmith)
              .fold<int>(0, (s, e) => s + e.enhanceLevel);
          strikePercentBonus += math.min(1.0, 0.01 * totalEnh);
        }
      case PathId.archer:
        if (activePathLevel >= 80) bossDamageBonus += 0.25;
        if (activePathLevel >= 100) apsBonus += 0.20;
      case PathId.monk:
        if (activePathLevel >= 100) {
          echoStrikeChance = (echoStrikeChance + 0.15).clamp(0.0, 0.95);
        }
      case PathId.alchemist:
        if (activePathLevel >= 80) strikePercentBonus += 0.20;
        if (activePathLevel >= 100) bossDamageBonus += 0.25;
      case PathId.puppeteer:
        if (activePathLevel >= 80) strikePercentBonus += 0.20;
      case PathId.merchant:
        if (activePathLevel >= 20) goldBonus += 0.25;
        if (activePathLevel >= 40) {
          final totalGoldLvls = baseStatLevels.values.fold<int>(
            0,
            (s, v) => s + v,
          );
          strikePercentBonus += 0.02 * (totalGoldLvls ~/ 10);
        }
        if (activePathLevel >= 80) artifactDropRaw += 0.05;
        if (activePathLevel >= 100) {
          goldBonus += 0.50;
          bossDamageBonus += 0.25;
        }
      case PathId.astronomer:
        if (activePathLevel >= 40) strikePercentBonus += 0.20;
        if (activePathLevel >= 80) {
          skillCdReduction = (skillCdReduction + 0.15).clamp(0.0, 0.65);
        }
      case PathId.musashi:
        if (activePathLevel >= 20) {
          apsBonus += 0.20;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 60) critMultiplierRaw += 0.35;
        if (activePathLevel >= 80) bossDamageBonus += 0.30;
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.40;
          echoStrikeChance = (echoStrikeChance + 0.20).clamp(0.0, 0.95);
        }
      case PathId.arthur:
        if (activePathLevel >= 20) strikePercentBonus += 0.25;
        if (activePathLevel >= 40) bossDamageBonus += 0.30;
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.25;
          apsBonus += 0.15;
        }
        if (activePathLevel >= 100) {
          bossDamageBonus += 0.45;
          strikePercentBonus += 0.25;
        }
      case PathId.sunWukong:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          critChanceRaw += 0.10;
        }
        if (activePathLevel >= 60) {
          critMultiplierRaw += 0.30;
          bossDamageBonus += 0.20;
        }
        if (activePathLevel >= 100) strikePercentBonus += 0.35;
      case PathId.joan:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.15;
          strikePercentBonus += 0.20;
        }
        if (activePathLevel >= 40) apsBonus += 0.20;
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.35;
          bossDamageBonus += 0.25;
        }
        if (activePathLevel >= 100) strikePercentBonus += 0.40;
      case PathId.nezha:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.25;
        }
        if (activePathLevel >= 80) {
          echoStrikeChance = (echoStrikeChance + 0.30).clamp(0.0, 0.95);
          critMultiplierRaw += 0.40;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          bossDamageBonus += 0.30;
        }
      case PathId.gilgamesh:
        if (activePathLevel >= 20) {
          goldBonus += 0.50;
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 40) bossDamageBonus += 0.40;
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.45;
          critChanceRaw += 0.20;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.55;
          echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
        }
      case PathId.susanoo:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 40) bossDamageBonus += 0.40;
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.45;
          echoStrikeChance = (echoStrikeChance + 0.20).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          apsBonus += 0.20;
        }
      case PathId.anubis:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.20;
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          bossDamageBonus += 0.40;
          critMultiplierRaw += 0.30;
        }
        if (activePathLevel >= 80) {
          strikePercentBonus += 0.40;
          apsBonus += 0.15;
        }
        if (activePathLevel >= 100) {
          bossDamageBonus += 0.50;
          critMultiplierRaw += 0.40;
        }
      case PathId.athena:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.20;
          apsBonus += 0.20;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.30;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.40;
          apsBonus += 0.20;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.45;
          bossDamageBonus += 0.35;
        }
      case PathId.cuChulainn:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.30;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.50;
          apsBonus += 0.25;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.45;
          echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
        }
      case PathId.tesla:
        if (activePathLevel >= 20) {
          apsBonus += 0.30;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          echoStrikeChance = (echoStrikeChance + 0.20).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.45;
          bossDamageBonus += 0.25;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          apsBonus += 0.25;
        }
      case PathId.daVinci:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.20;
          goldBonus += 0.30;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.30;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.40;
          materialBonus += 0.30;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          apsBonus += 0.25;
        }
      case PathId.simoHayha:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.25;
          bossDamageBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          critMultiplierRaw += 0.50;
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 80) {
          bossDamageBonus += 0.45;
          critChanceRaw += 0.20;
        }
        if (activePathLevel >= 100) {
          critMultiplierRaw += 0.65;
          strikePercentBonus += 0.45;
        }
      case PathId.bruceLee:
        if (activePathLevel >= 20) {
          apsBonus += 0.35;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 40) {
          echoStrikeChance = (echoStrikeChance + 0.30).clamp(0.0, 0.95);
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.45;
          apsBonus += 0.30;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.45;
          echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
        }
      case PathId.huaMulan:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          strikePercentBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          bossDamageBonus += 0.35;
          critChanceRaw += 0.15;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.40;
          echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          bossDamageBonus += 0.30;
        }
      case PathId.genghisKhan:
        if (activePathLevel >= 20) {
          apsBonus += 0.25;
          critChanceRaw += 0.20;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.35;
        }
        if (activePathLevel >= 80) {
          goldBonus += 0.45;
          critMultiplierRaw += 0.40;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.55;
          apsBonus += 0.25;
        }
      case PathId.mahoraga:
        if (activePathLevel >= 20) {
          strikePercentBonus += 0.30;
          apsBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          bossDamageBonus += 0.45;
          critChanceRaw += 0.20;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.50;
          echoStrikeChance = (echoStrikeChance + 0.30).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.65;
          bossDamageBonus += 0.45;
        }
      case PathId.sukuna:
        if (activePathLevel >= 20) {
          strikePercentBonus += 0.35;
          apsBonus += 0.30;
        }
        if (activePathLevel >= 40) {
          bossDamageBonus += 0.45;
          critChanceRaw += 0.25;
        }
        if (activePathLevel >= 80) {
          echoStrikeChance = (echoStrikeChance + 0.35).clamp(0.0, 0.95);
          critMultiplierRaw += 0.55;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.70;
          bossDamageBonus += 0.45;
        }
      case PathId.gojo:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.25;
          apsBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.40;
          bossDamageBonus += 0.40;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.60;
          echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.65;
          bossDamageBonus += 0.35;
        }
      case PathId.nanami:
        if (activePathLevel >= 20) {
          critChanceRaw += 0.30;
          critMultiplierRaw += 0.30;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.35;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.55;
          apsBonus += 0.25;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.50;
          bossDamageBonus += 0.40;
        }
      case PathId.frieren:
        if (activePathLevel >= 20) {
          strikePercentBonus += 0.30;
          apsBonus += 0.25;
        }
        if (activePathLevel >= 40) {
          critChanceRaw += 0.25;
          bossDamageBonus += 0.45;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.50;
          echoStrikeChance = (echoStrikeChance + 0.30).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.65;
          bossDamageBonus += 0.45;
        }
      case PathId.stark:
        if (activePathLevel >= 20) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.35;
        }
        if (activePathLevel >= 40) {
          critChanceRaw += 0.20;
          critMultiplierRaw += 0.35;
        }
        if (activePathLevel >= 80) {
          strikePercentBonus += 0.45;
          apsBonus += 0.20;
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.60;
          bossDamageBonus += 0.45;
        }
      case PathId.himmel:
        if (activePathLevel >= 20) {
          apsBonus += 0.35;
          critChanceRaw += 0.20;
        }
        if (activePathLevel >= 40) {
          strikePercentBonus += 0.35;
          bossDamageBonus += 0.35;
        }
        if (activePathLevel >= 80) {
          critMultiplierRaw += 0.45;
          echoStrikeChance = (echoStrikeChance + 0.30).clamp(0.0, 0.95);
        }
        if (activePathLevel >= 100) {
          strikePercentBonus += 0.55;
          bossDamageBonus += 0.40;
        }
    }

    // Myth Class global Specialty scaling (active or Lv. 100 Mastered).
    final musashiN = effectiveSpecialty(PathId.musashi);
    if (musashiN > 0) {
      echoStrikeChance = (echoStrikeChance + 0.02 * musashiN).clamp(0.0, 0.95);
    }
    final arthurN = effectiveSpecialty(PathId.arthur);
    if (arthurN > 0) {
      bossDamageBonus += 0.03 * arthurN;
      strikePercentBonus += 0.02 * arthurN;
    }
    final joanN = effectiveSpecialty(PathId.joan);
    if (joanN > 0) {
      strikePercentBonus += (0.015 * joanN).clamp(0.0, 2.50);
    }

    // Joan Ultimate: Orléans Rally (+40% Global DPS & +20% Crit Chance)
    if (equippedUltimates.contains(PathId.joan)) {
      strikePercentBonus += 0.40;
      critChanceRaw += 0.20;
    }
    // Arthur Ultimate: Excalibur Dawn (+25% Boss Damage passive aura)
    if (equippedUltimates.contains(PathId.arthur)) {
      bossDamageBonus += 0.25;
    }

    // Expanded Mythic global Specialty scaling & equipped Ultimate passives
    final nezhaN = effectiveSpecialty(PathId.nezha);
    if (nezhaN > 0) {
      apsBonus += (0.015 * nezhaN).clamp(0.0, 2.5);
      strikePercentBonus += 0.025 * nezhaN;
    }
    final gilgN = effectiveSpecialty(PathId.gilgamesh);
    if (gilgN > 0) {
      strikePercentBonus += 0.03 * gilgN;
      goldBonus += 0.08 * gilgN;
    }
    final susanooN = effectiveSpecialty(PathId.susanoo);
    if (susanooN > 0) {
      strikePercentBonus += 0.03 * susanooN;
      critMultiplierRaw += 0.08 * susanooN;
    }
    final anubisN = effectiveSpecialty(PathId.anubis);
    if (anubisN > 0) {
      bossDamageBonus += 0.035 * anubisN;
      corrosionBonus = (corrosionBonus + 0.02 * anubisN).clamp(0.0, 3.0);
    }
    final athenaN = effectiveSpecialty(PathId.athena);
    if (athenaN > 0) {
      critChanceRaw += 0.01 * athenaN;
      bossDamageBonus += 0.03 * athenaN;
    }
    final cuN = effectiveSpecialty(PathId.cuChulainn);
    if (cuN > 0) {
      bossDamageBonus += 0.04 * cuN;
      critMultiplierRaw += 0.08 * cuN;
    }
    final teslaN = effectiveSpecialty(PathId.tesla);
    if (teslaN > 0) {
      apsBonus += (0.015 * teslaN).clamp(0.0, 2.5);
      strikePercentBonus += 0.025 * teslaN;
    }
    final daVinciN = effectiveSpecialty(PathId.daVinci);
    if (daVinciN > 0) {
      goldBonus += 0.06 * daVinciN;
      materialBonus += 0.05 * daVinciN;
      strikePercentBonus += 0.02 * daVinciN;
    }
    final simoN = effectiveSpecialty(PathId.simoHayha);
    if (simoN > 0) {
      critChanceRaw += 0.012 * simoN;
      critMultiplierRaw += 0.15 * simoN;
    }
    final bruceN = effectiveSpecialty(PathId.bruceLee);
    if (bruceN > 0) {
      apsBonus += (0.02 * bruceN).clamp(0.0, 3.0);
      echoStrikeChance = (echoStrikeChance + 0.015 * bruceN).clamp(0.0, 0.95);
    }
    final mulanN = effectiveSpecialty(PathId.huaMulan);
    if (mulanN > 0) {
      strikePercentBonus += 0.025 * mulanN;
      bossDamageBonus += 0.025 * mulanN;
    }
    final khanN = effectiveSpecialty(PathId.genghisKhan);
    if (khanN > 0) {
      strikePercentBonus += 0.03 * khanN;
      goldBonus += 0.06 * khanN;
    }
    final mahoN = effectiveSpecialty(PathId.mahoraga);
    if (mahoN > 0) {
      strikePercentBonus += 0.035 * mahoN;
      bossDamageBonus += 0.035 * mahoN;
    }
    final sukunaN = effectiveSpecialty(PathId.sukuna);
    if (sukunaN > 0) {
      strikePercentBonus += 0.04 * sukunaN;
      critMultiplierRaw += 0.12 * sukunaN;
    }
    final gojoN = effectiveSpecialty(PathId.gojo);
    if (gojoN > 0) {
      critChanceRaw += 0.012 * gojoN;
      critMultiplierRaw += 0.12 * gojoN;
      strikePercentBonus += 0.03 * gojoN;
    }
    final nanamiN = effectiveSpecialty(PathId.nanami);
    if (nanamiN > 0) {
      critChanceRaw += 0.015 * nanamiN;
      critMultiplierRaw += 0.14 * nanamiN;
    }
    final frierenN = effectiveSpecialty(PathId.frieren);
    if (frierenN > 0) {
      strikePercentBonus += 0.04 * frierenN;
      bossDamageBonus += 0.035 * frierenN;
    }
    final starkN = effectiveSpecialty(PathId.stark);
    if (starkN > 0) {
      flatStrike =
          flatStrike +
          (BigNum.powBase(1.055, starkN) - BigNum.one).scale(320.0);
      bossDamageBonus += 0.03 * starkN;
    }
    final himmelN = effectiveSpecialty(PathId.himmel);
    if (himmelN > 0) {
      apsBonus += (0.018 * himmelN).clamp(0.0, 2.5);
      strikePercentBonus += 0.03 * himmelN;
    }

    if (equippedUltimates.contains(PathId.nezha)) {
      apsBonus += 0.45;
      strikePercentBonus += 0.35;
    }
    if (equippedUltimates.contains(PathId.gilgamesh)) {
      strikePercentBonus += 0.50;
      goldBonus += 0.40;
    }
    if (equippedUltimates.contains(PathId.susanoo)) {
      strikePercentBonus += 0.45;
      critMultiplierRaw += 0.35;
    }
    if (equippedUltimates.contains(PathId.anubis)) {
      corrosionBonus = (corrosionBonus + 0.45).clamp(0.0, 3.0);
      bossDamageBonus += 0.35;
    }
    if (equippedUltimates.contains(PathId.athena)) {
      critChanceRaw += 0.25;
      bossDamageBonus += 0.30;
      strikePercentBonus += 0.20;
    }
    if (equippedUltimates.contains(PathId.cuChulainn)) {
      bossDamageBonus += 0.50;
      critMultiplierRaw += 0.40;
    }
    if (equippedUltimates.contains(PathId.tesla)) {
      apsBonus += 0.35;
      strikePercentBonus += 0.40;
    }
    if (equippedUltimates.contains(PathId.daVinci)) {
      strikePercentBonus += 0.35;
      goldBonus += 0.35;
      materialBonus += 0.30;
    }
    if (equippedUltimates.contains(PathId.simoHayha)) {
      critChanceRaw += 0.30;
      critMultiplierRaw += 0.60;
    }
    if (equippedUltimates.contains(PathId.bruceLee)) {
      apsBonus += 0.55;
      echoStrikeChance = (echoStrikeChance + 0.25).clamp(0.0, 0.95);
    }
    if (equippedUltimates.contains(PathId.huaMulan)) {
      strikePercentBonus += 0.40;
      apsBonus += 0.25;
      bossDamageBonus += 0.25;
    }
    if (equippedUltimates.contains(PathId.genghisKhan)) {
      strikePercentBonus += 0.45;
      bossDamageBonus += 0.35;
      goldBonus += 0.30;
    }
    if (equippedUltimates.contains(PathId.mahoraga)) {
      strikePercentBonus += 0.55;
      bossDamageBonus += 0.40;
    }
    if (equippedUltimates.contains(PathId.sukuna)) {
      strikePercentBonus += 0.60;
      critMultiplierRaw += 0.55;
    }
    if (equippedUltimates.contains(PathId.gojo)) {
      critChanceRaw += 0.30;
      critMultiplierRaw += 0.60;
      strikePercentBonus += 0.50;
    }
    if (equippedUltimates.contains(PathId.nanami)) {
      critChanceRaw += 0.35;
      critMultiplierRaw += 0.55;
      bossDamageBonus += 0.40;
    }
    if (equippedUltimates.contains(PathId.frieren)) {
      strikePercentBonus += 0.60;
      bossDamageBonus += 0.50;
    }
    if (equippedUltimates.contains(PathId.stark)) {
      strikePercentBonus += 0.60;
      bossDamageBonus += 0.45;
    }
    if (equippedUltimates.contains(PathId.himmel)) {
      apsBonus += 0.45;
      strikePercentBonus += 0.45;
      bossDamageBonus += 0.35;
    }

    // Merchant Ultimate: Compound Ledger (+15% DPS per log10 of stockpiled Gold)
    if (equippedUltimates.contains(PathId.merchant) && !gold.isZero) {
      final orders = math.max(0, gold.exponent);
      strikePercentBonus += 0.15 * orders;
    }

    void applyRoll(ArtifactStatType type, double value) {
      final boosted = value * kArtifactStatScaleBoost;
      switch (type) {
        case ArtifactStatType.flatStrike:
          flatStrike = flatStrike + BigNum.fromDouble(boosted);
        case ArtifactStatType.strikePercent:
          strikePercentBonus += boosted / 100.0;
        case ArtifactStatType.attackSpeedPercent:
          apsBonus += boosted / 100.0;
        case ArtifactStatType.critChancePercent:
          critChanceRaw += boosted / 100.0;
        case ArtifactStatType.critMultiplierPercent:
          critMultiplierRaw += boosted / 100.0;
        case ArtifactStatType.bossDamagePercent:
          bossDamageBonus += boosted / 100.0;
        case ArtifactStatType.goldPercent:
          goldBonus += boosted / 100.0;
        case ArtifactStatType.materialDropPercent:
          materialBonus += boosted / 100.0;
        case ArtifactStatType.artifactDropPercent:
          artifactDropRaw += boosted / 100.0;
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
        case PathId.archer:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.08;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.35;
            bossDamageBonus += 0.20;
          }
        case PathId.monk:
          if (setBonus.hasTwoPiece) apsBonus += 0.15;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.25;
            apsBonus += 0.20;
          }
        case PathId.alchemist:
          if (setBonus.hasTwoPiece) bossDamageBonus += 0.25;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.35;
            materialBonus += 0.25;
          }
        case PathId.puppeteer:
          if (setBonus.hasTwoPiece) apsBonus += 0.20;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.30;
            strikePercentBonus += 0.25;
          }
        case PathId.merchant:
          if (setBonus.hasTwoPiece) goldBonus += 0.35;
          if (setBonus.hasFourPiece) {
            artifactDropRaw += 0.05;
            bossDamageBonus += 0.35;
          }
        case PathId.astronomer:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.25;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.35;
            apsBonus += 0.15;
          }
        case PathId.musashi:
          if (setBonus.hasTwoPiece) apsBonus += 0.20;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.45;
            strikePercentBonus += 0.30;
          }
        case PathId.arthur:
          if (setBonus.hasTwoPiece) bossDamageBonus += 0.30;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.40;
            bossDamageBonus += 0.35;
          }
        case PathId.sunWukong:
          if (setBonus.hasTwoPiece) apsBonus += 0.25;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.35;
            apsBonus += 0.25;
          }
        case PathId.joan:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.12;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.40;
            bossDamageBonus += 0.30;
          }
        case PathId.nezha:
          if (setBonus.hasTwoPiece) apsBonus += 0.25;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.45;
            bossDamageBonus += 0.35;
          }
        case PathId.gilgamesh:
          if (setBonus.hasTwoPiece) {
            goldBonus += 0.35;
            strikePercentBonus += 0.20;
          }
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.50;
            bossDamageBonus += 0.35;
          }
        case PathId.susanoo:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.30;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.40;
            bossDamageBonus += 0.35;
          }
        case PathId.anubis:
          if (setBonus.hasTwoPiece) bossDamageBonus += 0.35;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.45;
            critMultiplierRaw += 0.30;
          }
        case PathId.athena:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.15;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.40;
            bossDamageBonus += 0.35;
          }
        case PathId.cuChulainn:
          if (setBonus.hasTwoPiece) bossDamageBonus += 0.35;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.50;
            apsBonus += 0.25;
          }
        case PathId.tesla:
          if (setBonus.hasTwoPiece) apsBonus += 0.25;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.45;
            critMultiplierRaw += 0.35;
          }
        case PathId.daVinci:
          if (setBonus.hasTwoPiece) {
            materialBonus += 0.25;
            goldBonus += 0.25;
          }
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.40;
            bossDamageBonus += 0.30;
          }
        case PathId.simoHayha:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.20;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.60;
            bossDamageBonus += 0.40;
          }
        case PathId.bruceLee:
          if (setBonus.hasTwoPiece) apsBonus += 0.35;
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.40;
            critMultiplierRaw += 0.35;
          }
        case PathId.huaMulan:
          if (setBonus.hasTwoPiece) {
            strikePercentBonus += 0.25;
            apsBonus += 0.15;
          }
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.40;
            critMultiplierRaw += 0.30;
          }
        case PathId.genghisKhan:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.30;
          if (setBonus.hasFourPiece) {
            apsBonus += 0.35;
            bossDamageBonus += 0.35;
          }
        case PathId.mahoraga:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.35;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.50;
            apsBonus += 0.35;
          }
        case PathId.sukuna:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.40;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.60;
            bossDamageBonus += 0.45;
          }
        case PathId.gojo:
          if (setBonus.hasTwoPiece) {
            critChanceRaw += 0.20;
            strikePercentBonus += 0.25;
          }
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.55;
            bossDamageBonus += 0.45;
          }
        case PathId.nanami:
          if (setBonus.hasTwoPiece) critChanceRaw += 0.25;
          if (setBonus.hasFourPiece) {
            critMultiplierRaw += 0.55;
            bossDamageBonus += 0.35;
          }
        case PathId.frieren:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.40;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.50;
            critMultiplierRaw += 0.35;
          }
        case PathId.stark:
          if (setBonus.hasTwoPiece) strikePercentBonus += 0.40;
          if (setBonus.hasFourPiece) {
            bossDamageBonus += 0.55;
            critMultiplierRaw += 0.30;
          }
        case PathId.himmel:
          if (setBonus.hasTwoPiece) {
            apsBonus += 0.30;
            critChanceRaw += 0.15;
          }
          if (setBonus.hasFourPiece) {
            strikePercentBonus += 0.45;
            bossDamageBonus += 0.40;
          }
      }
    }

    final attackSpeed =
        math.max(0.1, formulas.kBaseAps + apsBonus) *
        (activePath == PathId.rogue ? 1.4 : 1.0);
    final critChance = critChanceRaw.clamp(0.0, 1.0);
    final canSuperCrit =
        equippedUltimates.contains(PathId.archer) ||
        (activePath == PathId.archer && activePathLevel >= 40) ||
        effectiveSpecialty(PathId.archer) > 0;
    final superCritChance = canSuperCrit && critChanceRaw > 1.0
        ? (critChanceRaw - 1.0).clamp(0.0, 1.0)
        : 0.0;
    final critMultiplier = math.max(1.0, critMultiplierRaw);
    final bossDamageMult = math.max(1.0, 1.0 + bossDamageBonus);
    final goldMultiplier = math.max(1.0, 1.0 + goldBonus);
    final classLevelMaterialMult = formulas.classLevelMaterialMultiplier(
      activePathLevel,
    );
    final materialMultiplier =
        math.max(1.0, 1.0 + materialBonus) * classLevelMaterialMult;
    final artifactDropChance = artifactDropRaw.clamp(0.0, 1.0);
    final corrosionDamageMult = 1.0 + corrosionBonus;
    final skillCooldownMult = (1.0 - skillCdReduction).clamp(0.35, 1.0);

    final baseBossTimer =
        formulas.kBossTimerSeconds +
        ShrineType.bossTimer.bonusAtLevel(
          shrineLevels[ShrineType.bossTimer] ?? 0,
        );
    // Astronomer Ultimate: Eclipse Dial slows boss timer by 20% (1.25x effective duration)
    final bossTimerSeconds = equippedUltimates.contains(PathId.astronomer)
        ? baseBossTimer * 1.25
        : baseBossTimer;
    final offlineCapSeconds =
        formulas.kMaxOfflineSeconds +
        ShrineType.offlineCap
            .bonusAtLevel(shrineLevels[ShrineType.offlineCap] ?? 0)
            .round();
    final salvageYieldMultiplier = 1.0 + salvageBonus;

    final resonance = formulas.globalResonance(safeM);
    final scaledStrike = (flatStrike * charPowerMult).scale(
      (1.0 + strikePercentBonus) * constDpsMult * socketConstellationOverdrive,
    );

    final superCritMult = equippedUltimates.contains(PathId.archer)
        ? critMultiplier * 2.0
        : critMultiplier * 1.5;
    final normalCritEv =
        (1.0 - critChance) +
        critChance *
            ((1.0 - superCritChance) * critMultiplier +
                superCritChance * superCritMult);
    final critEv = equippedUltimates.contains(PathId.rogue)
        ? (4.0 * normalCritEv + 4.0 * critMultiplier) / 5.0
        : normalCritEv;
    final echoMult =
        1.0 +
        echoStrikeChance *
            (activePath == PathId.monk && activePathLevel >= 100 ? 1.15 : 1.0) +
        (equippedUltimates.contains(PathId.monk)
            ? 0.30 * ultMult(PathId.monk)
            : 0.0);
    final directDps = (scaledStrike * resonance).scale(
      attackSpeed * critEv * echoMult * corrosionDamageMult,
    );

    final BigNum dotDps;
    final mageN = effectiveSpecialty(PathId.mage);
    if (activePath == PathId.mage) {
      final dotRate = (1.0 + 0.30 * mageN) * constSkillMult;
      dotDps = (scaledStrike * resonance).scale(dotRate * corrosionDamageMult);
    } else if (equippedUltimates.contains(PathId.mage)) {
      final dotRate = (1.0 + 0.30 * mageN) * ultMult(PathId.mage);
      dotDps = (scaledStrike * resonance).scale(
        0.10 * dotRate * corrosionDamageMult,
      );
    } else {
      dotDps = BigNum.zero;
    }

    final BigNum summonDps;
    final puppeteerN = effectiveSpecialty(PathId.puppeteer);
    final craneRate = 1.0 + 0.35 * puppeteerN;
    var craneFactor = 0.0;
    if (activePath == PathId.puppeteer && activePathLevel >= 20) {
      craneFactor += (activePathLevel >= 100 ? 0.875 : 0.35) * constSkillMult;
    }
    if (equippedUltimates.contains(PathId.puppeteer)) {
      craneFactor += 0.80 * ultMult(PathId.puppeteer);
    }
    summonDps = craneFactor > 0.0
        ? (scaledStrike * resonance).scale(
            craneFactor * craneRate * corrosionDamageMult,
          )
        : BigNum.zero;

    return PlayerStatSummary(
      totalPathLevelUps: safeLevelUps,
      pathLevelUpStrikeBonus: lvlUpStrike,
      pathLevelUpStrikePercentBonus: lvlUpStrikePercent,
      characterPowerMultiplier: charPowerMult,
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
      effectiveDps: directDps + dotDps + summonDps,
      activeSetBonuses: activeSetBonuses,
      superCritChance: superCritChance,
      echoStrikeChance: echoStrikeChance,
      corrosionDamageMult: corrosionDamageMult,
      skillCooldownMult: skillCooldownMult,
    );
  }
}
