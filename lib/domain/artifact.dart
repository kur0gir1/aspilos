import 'dart:math' as math;

import 'bignum.dart';
import 'formulas.dart';
import 'path_id.dart';

const int kMaxArtifactBagCapacity = 100;
const int kMaxArtifactEnhanceLevel = 50;

/// Stat types rollable on artifact main stats and substats.
///
/// Percentage stats store percentage points (e.g., `25.0` represents `+25%`).
enum ArtifactStatType {
  flatStrike(id: 'flat_strike', displayName: 'Flat Strike', isPercent: false),
  strikePercent(id: 'strike_percent', displayName: 'Strike %', isPercent: true),
  attackSpeedPercent(
    id: 'attack_speed_percent',
    displayName: 'Attack Speed %',
    isPercent: true,
  ),
  critChancePercent(
    id: 'crit_chance_percent',
    displayName: 'Crit Chance %',
    isPercent: true,
  ),
  critMultiplierPercent(
    id: 'crit_multiplier_percent',
    displayName: 'Crit Multiplier %',
    isPercent: true,
  ),
  bossDamagePercent(
    id: 'boss_damage_percent',
    displayName: 'Boss Damage %',
    isPercent: true,
  ),
  goldPercent(id: 'gold_percent', displayName: 'Gold %', isPercent: true),
  materialDropPercent(
    id: 'material_drop_percent',
    displayName: 'Material Drop %',
    isPercent: true,
  ),
  artifactDropPercent(
    id: 'artifact_drop_percent',
    displayName: 'Artifact Drop %',
    isPercent: true,
  );

  const ArtifactStatType({
    required this.id,
    required this.displayName,
    required this.isPercent,
  });

  final String id;
  final String displayName;
  final bool isPercent;
}

ArtifactStatType? artifactStatTypeFromString(String? id) {
  if (id == null) return null;
  for (final value in ArtifactStatType.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// The 5 equipment slots (`specs.md §5.10`).
enum ArtifactSlot {
  weapon(
    id: 'weapon',
    displayName: 'Blade / Brush',
    mainStatPool: <ArtifactStatType>[ArtifactStatType.flatStrike],
  ),
  inkstone(
    id: 'inkstone',
    displayName: 'Inkstone',
    mainStatPool: <ArtifactStatType>[ArtifactStatType.strikePercent],
  ),
  seal(
    id: 'seal',
    displayName: 'Hanko Seal',
    mainStatPool: <ArtifactStatType>[
      ArtifactStatType.attackSpeedPercent,
      ArtifactStatType.critChancePercent,
    ],
  ),
  scroll(
    id: 'scroll',
    displayName: 'Scroll',
    mainStatPool: <ArtifactStatType>[
      ArtifactStatType.critMultiplierPercent,
      ArtifactStatType.bossDamagePercent,
    ],
  ),
  mantle(
    id: 'mantle',
    displayName: 'Mantle',
    mainStatPool: <ArtifactStatType>[
      ArtifactStatType.goldPercent,
      ArtifactStatType.materialDropPercent,
      ArtifactStatType.artifactDropPercent,
    ],
  );

  const ArtifactSlot({
    required this.id,
    required this.displayName,
    required this.mainStatPool,
  });

  final String id;
  final String displayName;
  final List<ArtifactStatType> mainStatPool;
}

ArtifactSlot? artifactSlotFromString(String? id) {
  if (id == null) return null;
  for (final value in ArtifactSlot.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// 10-tier ROYGBIV + White/Black/Rainbow rarity ladder (`specs.md §5.10`).
enum ArtifactRarity {
  red(
    tierIndex: 0,
    tag: 'R1 RED',
    displayName: 'Red',
    minFloor: 1,
    scale: 1.0,
    substatCount: 1,
    salvageDust: 15,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  orange(
    tierIndex: 1,
    tag: 'R2 ORANGE',
    displayName: 'Orange',
    minFloor: 15,
    scale: 1.3,
    substatCount: 1,
    salvageDust: 30,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  yellow(
    tierIndex: 2,
    tag: 'R3 YELLOW',
    displayName: 'Yellow',
    minFloor: 35,
    scale: 1.7,
    substatCount: 2,
    salvageDust: 55,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  green(
    tierIndex: 3,
    tag: 'R4 GREEN',
    displayName: 'Green',
    minFloor: 60,
    scale: 2.2,
    substatCount: 2,
    salvageDust: 95,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  blue(
    tierIndex: 4,
    tag: 'R5 BLUE',
    displayName: 'Blue',
    minFloor: 90,
    scale: 2.9,
    substatCount: 3,
    salvageDust: 150,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  indigo(
    tierIndex: 5,
    tag: 'R6 INDIGO',
    displayName: 'Indigo',
    minFloor: 130,
    scale: 3.8,
    substatCount: 3,
    salvageDust: 240,
    salvageReforgeStones: 0,
    hasUniqueEffect: false,
  ),
  violet(
    tierIndex: 6,
    tag: 'R7 VIOLET',
    displayName: 'Violet',
    minFloor: 180,
    scale: 5.0,
    substatCount: 4,
    salvageDust: 380,
    salvageReforgeStones: 1,
    hasUniqueEffect: false,
  ),
  white(
    tierIndex: 7,
    tag: 'R8 WHITE',
    displayName: 'White',
    minFloor: 250,
    scale: 7.0,
    substatCount: 4,
    salvageDust: 600,
    salvageReforgeStones: 2,
    hasUniqueEffect: true,
  ),
  black(
    tierIndex: 8,
    tag: 'R9 BLACK',
    displayName: 'Black',
    minFloor: 350,
    scale: 10.0,
    substatCount: 4,
    salvageDust: 950,
    salvageReforgeStones: 4,
    hasUniqueEffect: true,
  ),
  rainbow(
    tierIndex: 9,
    tag: 'R10 RAINBOW',
    displayName: 'Rainbow',
    minFloor: 500,
    scale: 15.0,
    substatCount: 4,
    salvageDust: 1500,
    salvageReforgeStones: 8,
    hasUniqueEffect: true,
  );

  const ArtifactRarity({
    required this.tierIndex,
    required this.tag,
    required this.displayName,
    required this.minFloor,
    required this.scale,
    required this.substatCount,
    required this.salvageDust,
    required this.salvageReforgeStones,
    required this.hasUniqueEffect,
  });

  final int tierIndex;
  final String tag;
  final String displayName;
  final int minFloor;
  final double scale;
  final int substatCount;
  final int salvageDust;
  final int salvageReforgeStones;
  final bool hasUniqueEffect;

  String get id => name;

  /// Per-rarity enhance level cap: Red `+5`, Orange `+10`, ..., Rainbow `+50`.
  int get maxEnhanceLevel => 5 * (tierIndex + 1);
}

ArtifactRarity? artifactRarityFromString(String? id) {
  if (id == null) return null;
  for (final value in ArtifactRarity.values) {
    if (value.name == id || value.tag == id) return value;
  }
  return null;
}

List<ArtifactRarity> eligibleRaritiesForFloor(int floor) {
  final f = math.max(1, floor);
  return ArtifactRarity.values
      .where((r) => f >= r.minFloor)
      .toList(growable: false);
}

/// Immutable main-stat or substat roll on an [ArtifactItem].
class ArtifactStatRoll {
  const ArtifactStatRoll({
    required this.type,
    required this.value,
    this.upgradeCount = 0,
  });

  final ArtifactStatType type;
  final double value;

  /// Number of `+5` enhance breakpoint upgrades rolled onto this substat.
  final int upgradeCount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type.id,
    'value': value,
    if (upgradeCount > 0) 'rolls': upgradeCount,
  };

  factory ArtifactStatRoll.fromJson(Map<String, dynamic> json) {
    final parsedType =
        artifactStatTypeFromString(json['type'] as String?) ??
        ArtifactStatType.flatStrike;
    final rawVal = json['value'];
    final val = (rawVal is num && rawVal.isFinite) ? rawVal.toDouble() : 0.0;
    final rawRolls = json['rolls'];
    final rolls = rawRolls is num ? math.max(0, rawRolls.toInt()) : 0;
    return ArtifactStatRoll(
      type: parsedType,
      value: math.max(0.0, val),
      upgradeCount: rolls,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ArtifactStatRoll &&
            type == other.type &&
            value == other.value &&
            upgradeCount == other.upgradeCount);
  }

  @override
  int get hashCode => Object.hash(type, value, upgradeCount);
}

/// Evaluated numeric contribution of a [UniqueEffectId] for a given rarity.
class UniqueEffectBonuses {
  const UniqueEffectBonuses({
    this.flatStrike = 0.0,
    this.strikePercent = 0.0,
    this.attackSpeedPercent = 0.0,
    this.critChancePercent = 0.0,
    this.critMultiplierPercent = 0.0,
    this.bossDamagePercent = 0.0,
    this.goldPercent = 0.0,
    this.materialDropPercent = 0.0,
    this.artifactDropPercent = 0.0,
  });

  final double flatStrike;
  final double strikePercent;
  final double attackSpeedPercent;
  final double critChancePercent;
  final double critMultiplierPercent;
  final double bossDamagePercent;
  final double goldPercent;
  final double materialDropPercent;
  final double artifactDropPercent;
}

/// Unique effects rolled on White, Black, and Rainbow artifacts.
enum UniqueEffectId {
  prismaticSurge(id: 'prismatic_surge', displayName: 'Prismatic Surge'),
  inkEcho(id: 'ink_echo', displayName: 'Ink Echo'),
  executionEdge(id: 'execution_edge', displayName: 'Execution Edge'),
  gildedSeal(id: 'gilded_seal', displayName: 'Gilded Seal'),
  bossBane(id: 'boss_bane', displayName: 'Boss Bane'),
  swiftBrush(id: 'swift_brush', displayName: 'Swift Brush');

  const UniqueEffectId({required this.id, required this.displayName});

  final String id;
  final String displayName;

  /// Returns exact stat bonuses granted for [rarity] and [masteredCount].
  UniqueEffectBonuses bonusesForRarity(
    ArtifactRarity rarity, {
    int masteredCount = 0,
  }) {
    if (!rarity.hasUniqueEffect) {
      return const UniqueEffectBonuses();
    }
    final m = masteredCount.clamp(0, PathId.values.length);
    switch (this) {
      case UniqueEffectId.prismaticSurge:
        final pct = switch (rarity) {
          ArtifactRarity.white => 15.0,
          ArtifactRarity.black => 30.0,
          ArtifactRarity.rainbow => 35.0 + 15.0 * m,
          _ => 0.0,
        };
        return UniqueEffectBonuses(strikePercent: pct);

      case UniqueEffectId.inkEcho:
        final apsPct = switch (rarity) {
          ArtifactRarity.white => 12.0,
          ArtifactRarity.black => 25.0,
          ArtifactRarity.rainbow => 30.0 + 10.0 * m,
          _ => 0.0,
        };
        return UniqueEffectBonuses(attackSpeedPercent: apsPct);

      case UniqueEffectId.executionEdge:
        return switch (rarity) {
          ArtifactRarity.white => const UniqueEffectBonuses(
            critChancePercent: 4.0,
            critMultiplierPercent: 30.0,
          ),
          ArtifactRarity.black => const UniqueEffectBonuses(
            critChancePercent: 8.0,
            critMultiplierPercent: 60.0,
          ),
          ArtifactRarity.rainbow => UniqueEffectBonuses(
            critChancePercent: 10.0 + 2.0 * m,
            critMultiplierPercent: 75.0 + 25.0 * m,
          ),
          _ => const UniqueEffectBonuses(),
        };

      case UniqueEffectId.gildedSeal:
        final pct = switch (rarity) {
          ArtifactRarity.white => 25.0,
          ArtifactRarity.black => 55.0,
          ArtifactRarity.rainbow => 60.0 + 25.0 * m,
          _ => 0.0,
        };
        return UniqueEffectBonuses(goldPercent: pct, materialDropPercent: pct);

      case UniqueEffectId.bossBane:
        final bossPct = switch (rarity) {
          ArtifactRarity.white => 20.0,
          ArtifactRarity.black => 45.0,
          ArtifactRarity.rainbow => 50.0 + 20.0 * m,
          _ => 0.0,
        };
        return UniqueEffectBonuses(bossDamagePercent: bossPct);

      case UniqueEffectId.swiftBrush:
        return switch (rarity) {
          ArtifactRarity.white => const UniqueEffectBonuses(
            artifactDropPercent: 2.0,
            flatStrike: 50.0,
          ),
          ArtifactRarity.black => const UniqueEffectBonuses(
            artifactDropPercent: 5.0,
            flatStrike: 150.0,
          ),
          ArtifactRarity.rainbow => UniqueEffectBonuses(
            artifactDropPercent: 6.0 + 2.0 * m,
            flatStrike: 200.0 + 100.0 * m,
          ),
          _ => const UniqueEffectBonuses(),
        };
    }
  }

  /// Human-readable description tuned for White, Black (Mythic), and Rainbow (scales with M).
  String describeForRarity(ArtifactRarity rarity, {int masteredCount = 0}) {
    if (!rarity.hasUniqueEffect) {
      return 'No unique effect below White rarity.';
    }
    final b = bonusesForRarity(rarity, masteredCount: masteredCount);
    final tierLabel = switch (rarity) {
      ArtifactRarity.white => 'Base',
      ArtifactRarity.black => 'Mythic',
      ArtifactRarity.rainbow =>
        'Prismatic (M=${masteredCount.clamp(0, PathId.values.length)})',
      _ => '',
    };
    switch (this) {
      case UniqueEffectId.prismaticSurge:
        return '$tierLabel: +${b.strikePercent.toStringAsFixed(0)}% Strike Damage';
      case UniqueEffectId.inkEcho:
        return '$tierLabel: +${b.attackSpeedPercent.toStringAsFixed(0)}% Attack Speed';
      case UniqueEffectId.executionEdge:
        return '$tierLabel: +${b.critChancePercent.toStringAsFixed(0)}% Crit Chance & '
            '+${b.critMultiplierPercent.toStringAsFixed(0)}% Crit Multiplier';
      case UniqueEffectId.gildedSeal:
        return '$tierLabel: +${b.goldPercent.toStringAsFixed(0)}% Gold & Material Drops';
      case UniqueEffectId.bossBane:
        return '$tierLabel: +${b.bossDamagePercent.toStringAsFixed(0)}% Boss Damage';
      case UniqueEffectId.swiftBrush:
        return '$tierLabel: +${b.artifactDropPercent.toStringAsFixed(0)}% Artifact Drop & '
            '+${b.flatStrike.toStringAsFixed(0)} Flat Strike';
    }
  }
}

UniqueEffectId? uniqueEffectIdFromString(String? id) {
  if (id == null) return null;
  for (final value in UniqueEffectId.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// Immutable equipment piece in a player's bag or equipped slot.
class ArtifactItem {
  const ArtifactItem({
    required this.id,
    required this.setPath,
    required this.slot,
    required this.rarity,
    required this.itemFloor,
    required this.enhanceLevel,
    required this.isLocked,
    this.equippedSlot,
    required this.mainStat,
    required this.substats,
    this.uniqueEffect,
  });

  final String id;
  final PathId setPath;
  final ArtifactSlot slot;
  final ArtifactRarity rarity;
  final int itemFloor;
  final int enhanceLevel;
  final bool isLocked;
  final ArtifactSlot? equippedSlot;
  final ArtifactStatRoll mainStat;
  final List<ArtifactStatRoll> substats;
  final UniqueEffectId? uniqueEffect;

  double get effectiveMainValue => mainStat.value * (1.0 + 0.08 * enhanceLevel);

  int get maxEnhanceLevel => rarity.maxEnhanceLevel;

  bool get isMaxEnhanced => enhanceLevel >= maxEnhanceLevel;

  /// Deterministic sorting/comparison score across rarity, enhance, and rolled stats.
  double get powerScore {
    var score = (rarity.tierIndex + 1) * 1000.0 + enhanceLevel * 50.0;
    score += effectiveMainValue * (mainStat.type.isPercent ? 8.0 : 1.5);
    for (final sub in substats) {
      score += sub.value * (sub.type.isPercent ? 4.0 : 0.75);
    }
    if (uniqueEffect != null) {
      score += 250.0 * (rarity.tierIndex - ArtifactRarity.violet.tierIndex);
    }
    return score;
  }

  ArtifactItem copyWith({
    String? id,
    PathId? setPath,
    ArtifactSlot? slot,
    ArtifactRarity? rarity,
    int? itemFloor,
    int? enhanceLevel,
    bool? isLocked,
    ArtifactSlot? equippedSlot,
    bool clearEquippedSlot = false,
    ArtifactStatRoll? mainStat,
    List<ArtifactStatRoll>? substats,
    UniqueEffectId? uniqueEffect,
    bool clearUniqueEffect = false,
  }) {
    return ArtifactItem(
      id: id ?? this.id,
      setPath: setPath ?? this.setPath,
      slot: slot ?? this.slot,
      rarity: rarity ?? this.rarity,
      itemFloor: itemFloor ?? this.itemFloor,
      enhanceLevel: enhanceLevel ?? this.enhanceLevel,
      isLocked: isLocked ?? this.isLocked,
      equippedSlot: clearEquippedSlot
          ? null
          : (equippedSlot ?? this.equippedSlot),
      mainStat: mainStat ?? this.mainStat,
      substats: List<ArtifactStatRoll>.unmodifiable(substats ?? this.substats),
      uniqueEffect: clearUniqueEffect
          ? null
          : (uniqueEffect ?? this.uniqueEffect),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'setPath': setPath.id,
    'slot': slot.id,
    'rarity': rarity.id,
    'itemFloor': itemFloor,
    'enhanceLevel': enhanceLevel,
    'isLocked': isLocked,
    'equippedSlot': equippedSlot?.id,
    'mainStat': mainStat.toJson(),
    'substats': substats.map((s) => s.toJson()).toList(growable: false),
    'uniqueEffect': uniqueEffect?.id,
  };

  factory ArtifactItem.fromJson(Map<String, dynamic> json) {
    final rawSubstats = json['substats'];
    final parsedSubstats = <ArtifactStatRoll>[];
    if (rawSubstats is List) {
      for (final entry in rawSubstats) {
        if (entry is Map<String, dynamic>) {
          parsedSubstats.add(ArtifactStatRoll.fromJson(entry));
        } else if (entry is Map) {
          parsedSubstats.add(
            ArtifactStatRoll.fromJson(Map<String, dynamic>.from(entry)),
          );
        }
      }
    }

    final rawMain = json['mainStat'];
    final parsedMain = rawMain is Map<String, dynamic>
        ? ArtifactStatRoll.fromJson(rawMain)
        : rawMain is Map
        ? ArtifactStatRoll.fromJson(Map<String, dynamic>.from(rawMain))
        : const ArtifactStatRoll(type: ArtifactStatType.flatStrike, value: 1.0);

    final parsedRarity =
        artifactRarityFromString(json['rarity'] as String?) ??
        ArtifactRarity.red;

    return ArtifactItem(
      id: (json['id'] as String?) ?? '',
      setPath:
          pathIdFromString((json['setPath'] as String?) ?? '') ??
          PathId.warrior,
      slot:
          artifactSlotFromString(json['slot'] as String?) ??
          ArtifactSlot.weapon,
      rarity: parsedRarity,
      itemFloor: math.max(1, (json['itemFloor'] as int?) ?? 1),
      enhanceLevel: ((json['enhanceLevel'] as int?) ?? 0).clamp(
        0,
        parsedRarity.maxEnhanceLevel,
      ),
      isLocked: (json['isLocked'] as bool?) ?? false,
      equippedSlot: artifactSlotFromString(json['equippedSlot'] as String?),
      mainStat: parsedMain,
      substats: List<ArtifactStatRoll>.unmodifiable(parsedSubstats),
      uniqueEffect: uniqueEffectIdFromString(json['uniqueEffect'] as String?),
    );
  }
}

/// Static 2-piece and 4-piece class set definition (`specs.md §5.10`).
class SetBonusSpec {
  const SetBonusSpec({
    required this.pathId,
    required this.setName,
    required this.twoPieceDesc,
    required this.fourPieceDesc,
  });

  final PathId pathId;
  final String setName;
  final String twoPieceDesc;
  final String fourPieceDesc;
}

const Map<PathId, SetBonusSpec> kSetCatalog = <PathId, SetBonusSpec>{
  PathId.warrior: SetBonusSpec(
    pathId: PathId.warrior,
    setName: 'Iron Ledger',
    twoPieceDesc: '+25% Strike Damage',
    fourPieceDesc: '+40% Boss Damage & +15% Crit Multiplier',
  ),
  PathId.mage: SetBonusSpec(
    pathId: PathId.mage,
    setName: 'Lampblack Tome',
    twoPieceDesc: '+20% Strike Damage',
    fourPieceDesc: '+35% Boss Damage & +20% Material Drops',
  ),
  PathId.rogue: SetBonusSpec(
    pathId: PathId.rogue,
    setName: 'Graphite Shroud',
    twoPieceDesc: '+6% Crit Chance',
    fourPieceDesc: '+45% Crit Multiplier & +15% Attack Speed',
  ),
  PathId.scribe: SetBonusSpec(
    pathId: PathId.scribe,
    setName: 'Palimpsest Folio',
    twoPieceDesc: '+25% Material Drops',
    fourPieceDesc: '+30% Strike Damage & +30% Boss Damage',
  ),
  PathId.cook: SetBonusSpec(
    pathId: PathId.cook,
    setName: 'Salt & Cleaver',
    twoPieceDesc: '+15% Attack Speed',
    fourPieceDesc: '+25% Attack Speed & +30% Gold Gain',
  ),
  PathId.blacksmith: SetBonusSpec(
    pathId: PathId.blacksmith,
    setName: 'Forge Cinders',
    twoPieceDesc: '+30% Gold Gain',
    fourPieceDesc: '+40% Material Drops & +25% Strike Damage',
  ),
  PathId.archer: SetBonusSpec(
    pathId: PathId.archer,
    setName: 'Bamboo Quiver',
    twoPieceDesc: '+8% Crit Chance',
    fourPieceDesc: '+35% Crit Multiplier & +20% Boss Damage',
  ),
  PathId.monk: SetBonusSpec(
    pathId: PathId.monk,
    setName: 'Cinnabar Beads',
    twoPieceDesc: '+15% Attack Speed',
    fourPieceDesc: '+25% Strike Damage & +20% Attack Speed',
  ),
  PathId.alchemist: SetBonusSpec(
    pathId: PathId.alchemist,
    setName: 'Sulfur Alembic',
    twoPieceDesc: '+25% Boss Damage',
    fourPieceDesc: '+35% Strike Damage & +25% Material Drops',
  ),
  PathId.puppeteer: SetBonusSpec(
    pathId: PathId.puppeteer,
    setName: 'Washi Marionette',
    twoPieceDesc: '+20% Attack Speed',
    fourPieceDesc: '+30% Crit Multiplier & +25% Strike Damage',
  ),
  PathId.merchant: SetBonusSpec(
    pathId: PathId.merchant,
    setName: 'Gilded Abacus',
    twoPieceDesc: '+35% Gold Gain',
    fourPieceDesc: '+5% Artifact Drop & +35% Boss Damage',
  ),
  PathId.astronomer: SetBonusSpec(
    pathId: PathId.astronomer,
    setName: 'Eclipse Astrolabe',
    twoPieceDesc: '+25% Strike Damage',
    fourPieceDesc: '+35% Boss Damage & +15% Attack Speed',
  ),
  PathId.musashi: SetBonusSpec(
    pathId: PathId.musashi,
    setName: 'Five Rings Scrolls',
    twoPieceDesc: '+20% Attack Speed',
    fourPieceDesc: '+45% Crit Multiplier & +30% Strike Damage',
  ),
  PathId.arthur: SetBonusSpec(
    pathId: PathId.arthur,
    setName: 'Avalon Regalia',
    twoPieceDesc: '+30% Boss Damage',
    fourPieceDesc: '+40% Strike Damage & +35% Boss Damage',
  ),
  PathId.sunWukong: SetBonusSpec(
    pathId: PathId.sunWukong,
    setName: 'Cloud Sovereign',
    twoPieceDesc: '+25% Attack Speed',
    fourPieceDesc: '+35% Crit Multiplier & +25% Attack Speed',
  ),
  PathId.joan: SetBonusSpec(
    pathId: PathId.joan,
    setName: 'Orléans Standard',
    twoPieceDesc: '+12% Crit Chance',
    fourPieceDesc: '+40% Strike Damage & +30% Boss Damage',
  ),
  PathId.nezha: SetBonusSpec(
    pathId: PathId.nezha,
    setName: 'Wind-Fire Lotus',
    twoPieceDesc: '+25% Attack Speed',
    fourPieceDesc: '+45% Strike Damage & +35% Boss Damage',
  ),
  PathId.gilgamesh: SetBonusSpec(
    pathId: PathId.gilgamesh,
    setName: 'Gate of Babylon',
    twoPieceDesc: '+35% Gold Gain & +20% Strike Damage',
    fourPieceDesc: '+50% Strike Damage & +35% Boss Damage',
  ),
  PathId.susanoo: SetBonusSpec(
    pathId: PathId.susanoo,
    setName: 'Ame-no-Murakumo',
    twoPieceDesc: '+30% Strike Damage',
    fourPieceDesc: '+40% Crit Multiplier & +35% Boss Damage',
  ),
  PathId.anubis: SetBonusSpec(
    pathId: PathId.anubis,
    setName: 'Scales of Ma’at',
    twoPieceDesc: '+35% Boss Damage',
    fourPieceDesc: '+45% Strike Damage & +30% Crit Multiplier',
  ),
  PathId.athena: SetBonusSpec(
    pathId: PathId.athena,
    setName: 'Aegis Panoply',
    twoPieceDesc: '+15% Crit Chance',
    fourPieceDesc: '+40% Strike Damage & +35% Boss Damage',
  ),
  PathId.cuChulainn: SetBonusSpec(
    pathId: PathId.cuChulainn,
    setName: 'Gáe Bulg Regalia',
    twoPieceDesc: '+35% Boss Damage',
    fourPieceDesc: '+50% Crit Multiplier & +25% Attack Speed',
  ),
  PathId.tesla: SetBonusSpec(
    pathId: PathId.tesla,
    setName: 'Wardenclyffe Coils',
    twoPieceDesc: '+25% Attack Speed',
    fourPieceDesc: '+45% Strike Damage & +35% Crit Multiplier',
  ),
  PathId.daVinci: SetBonusSpec(
    pathId: PathId.daVinci,
    setName: 'Vitruvian Codex',
    twoPieceDesc: '+25% Material Drop & +25% Gold Gain',
    fourPieceDesc: '+40% Strike Damage & +30% Boss Damage',
  ),
  PathId.simoHayha: SetBonusSpec(
    pathId: PathId.simoHayha,
    setName: 'White Death Mantle',
    twoPieceDesc: '+20% Crit Chance',
    fourPieceDesc: '+60% Crit Multiplier & +40% Boss Damage',
  ),
  PathId.bruceLee: SetBonusSpec(
    pathId: PathId.bruceLee,
    setName: 'Jeet Kune Do',
    twoPieceDesc: '+35% Attack Speed',
    fourPieceDesc: '+40% Strike Damage & +35% Crit Multiplier',
  ),
  PathId.huaMulan: SetBonusSpec(
    pathId: PathId.huaMulan,
    setName: 'Magnolia Vanguard',
    twoPieceDesc: '+25% Strike Damage & +15% Attack Speed',
    fourPieceDesc: '+40% Boss Damage & +30% Crit Multiplier',
  ),
  PathId.genghisKhan: SetBonusSpec(
    pathId: PathId.genghisKhan,
    setName: 'Eternal Blue Sky',
    twoPieceDesc: '+30% Strike Damage',
    fourPieceDesc: '+35% Attack Speed & +35% Boss Damage',
  ),
  PathId.mahoraga: SetBonusSpec(
    pathId: PathId.mahoraga,
    setName: 'Eight-Handled Dharma',
    twoPieceDesc: '+35% Strike Damage',
    fourPieceDesc: '+50% Boss Damage & +35% Attack Speed',
  ),
  PathId.sukuna: SetBonusSpec(
    pathId: PathId.sukuna,
    setName: 'Malevolent Shrine',
    twoPieceDesc: '+40% Strike Damage',
    fourPieceDesc: '+60% Crit Multiplier & +45% Boss Damage',
  ),
  PathId.gojo: SetBonusSpec(
    pathId: PathId.gojo,
    setName: 'Six Eyes Limitless',
    twoPieceDesc: '+20% Crit Chance & +25% Strike Damage',
    fourPieceDesc: '+55% Crit Multiplier & +45% Boss Damage',
  ),
  PathId.nanami: SetBonusSpec(
    pathId: PathId.nanami,
    setName: '7:3 Ratio Suit',
    twoPieceDesc: '+25% Crit Chance',
    fourPieceDesc: '+55% Crit Multiplier & +35% Boss Damage',
  ),
  PathId.frieren: SetBonusSpec(
    pathId: PathId.frieren,
    setName: 'Height of Magic',
    twoPieceDesc: '+40% Strike Damage',
    fourPieceDesc: '+50% Boss Damage & +35% Crit Multiplier',
  ),
  PathId.stark: SetBonusSpec(
    pathId: PathId.stark,
    setName: 'Eisen Vanguard',
    twoPieceDesc: '+40% Strike Damage',
    fourPieceDesc: '+55% Boss Damage & +30% Crit Multiplier',
  ),
  PathId.himmel: SetBonusSpec(
    pathId: PathId.himmel,
    setName: 'Hero’s Blue Moon',
    twoPieceDesc: '+30% Attack Speed & +15% Crit Chance',
    fourPieceDesc: '+45% Strike Damage & +40% Boss Damage',
  ),
};

/// Active set threshold summary for an equipped loadout.
class ActiveSetBonus {
  const ActiveSetBonus({
    required this.pathId,
    required this.pieceCount,
    required this.hasTwoPiece,
    required this.hasFourPiece,
  });

  final PathId pathId;
  final int pieceCount;
  final bool hasTwoPiece;
  final bool hasFourPiece;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ActiveSetBonus &&
            pathId == other.pathId &&
            pieceCount == other.pieceCount &&
            hasTwoPiece == other.hasTwoPiece &&
            hasFourPiece == other.hasFourPiece);
  }

  @override
  int get hashCode =>
      Object.hash(pathId, pieceCount, hasTwoPiece, hasFourPiece);
}

/// Evaluates 2-piece & 4-piece class set bonuses for an equipped loadout (`specs.md §5.10`).
///
/// When [activePath] is provided, only pieces belonging to [activePath] count
/// toward set thresholds (strict class-locked loadouts; no flex off-piece).
List<ActiveSetBonus> computeActiveSetBonuses(
  Map<ArtifactSlot, ArtifactItem?> equipped, {
  PathId? activePath,
}) {
  final counts = <PathId, int>{};
  for (final slot in ArtifactSlot.values) {
    final item = equipped[slot];
    if (item == null) continue;
    if (activePath != null && item.setPath != activePath) continue;
    counts[item.setPath] = (counts[item.setPath] ?? 0) + 1;
  }

  final active = <ActiveSetBonus>[];
  for (final entry in counts.entries) {
    if (entry.value >= 2) {
      active.add(
        ActiveSetBonus(
          pathId: entry.key,
          pieceCount: entry.value,
          hasTwoPiece: entry.value >= 2,
          hasFourPiece: entry.value >= 4,
        ),
      );
    }
  }

  active.sort((a, b) {
    final countCmp = b.pieceCount.compareTo(a.pieceCount);
    if (countCmp != 0) return countCmp;
    return a.pathId.index.compareTo(b.pathId.index);
  });
  return List<ActiveSetBonus>.unmodifiable(active);
}

/// Deterministic artifact generator scaled by floor and rarity tier.
class ArtifactGenerator {
  const ArtifactGenerator._();

  static ArtifactItem rollFromFloor({
    required int floor,
    required PathId setPath,
    required math.Random random,
    required String id,
  }) {
    final safeFloor = math.max(1, floor);
    final rarity = _rollEligibleRarity(safeFloor, random);
    return rollWithRarity(
      floor: safeFloor,
      rarity: rarity,
      setPath: setPath,
      random: random,
      id: id,
    );
  }

  /// Generates an [ArtifactItem] with an explicit [rarity] (used by gacha pity/guarantees).
  static ArtifactItem rollWithRarity({
    required int floor,
    required ArtifactRarity rarity,
    required PathId setPath,
    required math.Random random,
    required String id,
  }) {
    final safeFloor = math.max(1, floor);
    final slot =
        ArtifactSlot.values[random.nextInt(ArtifactSlot.values.length)];

    final mainType =
        slot.mainStatPool[random.nextInt(slot.mainStatPool.length)];
    final mainStat = _rollStat(
      type: mainType,
      rarity: rarity,
      floor: safeFloor,
      random: random,
      isMainStat: true,
    );

    final substats = _rollSubstats(
      count: rarity.substatCount,
      excludedMain: mainType,
      rarity: rarity,
      floor: safeFloor,
      random: random,
    );

    final uniqueEffect = rarity.hasUniqueEffect
        ? UniqueEffectId.values[random.nextInt(UniqueEffectId.values.length)]
        : null;

    return ArtifactItem(
      id: id,
      setPath: setPath,
      slot: slot,
      rarity: rarity,
      itemFloor: safeFloor,
      enhanceLevel: 0,
      isLocked: false,
      equippedSlot: null,
      mainStat: mainStat,
      substats: substats,
      uniqueEffect: uniqueEffect,
    );
  }

  static ArtifactRarity _rollEligibleRarity(int floor, math.Random random) {
    final eligible = eligibleRaritiesForFloor(floor);
    if (eligible.length == 1) return eligible.first;

    // Weight favors recent tiers without making lower tiers impossible, while
    // keeping top mythic/prismatic tiers meaningfully rarer.
    final weights = <double>[];
    var totalWeight = 0.0;
    final maxTier = eligible.last.tierIndex;
    for (final rarity in eligible) {
      final tierGap = maxTier - rarity.tierIndex;
      final weight = switch (rarity) {
        ArtifactRarity.white => 12.0,
        ArtifactRarity.black => 5.0,
        ArtifactRarity.rainbow => 2.0,
        _ => math.max(6.0, 40.0 - tierGap * 5.0),
      };
      weights.add(weight);
      totalWeight += weight;
    }

    var roll = random.nextDouble() * totalWeight;
    for (var i = 0; i < eligible.length; i++) {
      roll -= weights[i];
      if (roll <= 0.0) {
        return eligible[i];
      }
    }
    return eligible.last;
  }

  static List<ArtifactStatRoll> _rollSubstats({
    required int count,
    required ArtifactStatType excludedMain,
    required ArtifactRarity rarity,
    required int floor,
    required math.Random random,
  }) {
    final candidates = ArtifactStatType.values
        .where((t) => t != excludedMain)
        .toList();
    // Deterministic Fisher-Yates shuffle using caller's Random.
    for (var i = candidates.length - 1; i > 0; i--) {
      final j = random.nextInt(i + 1);
      final tmp = candidates[i];
      candidates[i] = candidates[j];
      candidates[j] = tmp;
    }

    final rolls = <ArtifactStatRoll>[];
    final clampedCount = count.clamp(0, candidates.length);
    for (var i = 0; i < clampedCount; i++) {
      rolls.add(
        _rollStat(
          type: candidates[i],
          rarity: rarity,
          floor: floor,
          random: random,
          isMainStat: false,
        ),
      );
    }
    return List<ArtifactStatRoll>.unmodifiable(rolls);
  }

  static ArtifactStatRoll _rollStat({
    required ArtifactStatType type,
    required ArtifactRarity rarity,
    required int floor,
    required math.Random random,
    required bool isMainStat,
  }) {
    final floorScale = 1.0 + (floor - 1) * 0.025;
    final variance = 0.85 + random.nextDouble() * 0.30;
    final mult = rarity.scale * variance * (isMainStat ? 1.0 : 0.45);

    final rawValue = switch (type) {
      ArtifactStatType.flatStrike => 6.0 * mult * floorScale,
      ArtifactStatType.strikePercent => 8.0 * mult,
      ArtifactStatType.attackSpeedPercent => 4.0 * mult,
      ArtifactStatType.critChancePercent => 2.0 * mult,
      ArtifactStatType.critMultiplierPercent => 10.0 * mult,
      ArtifactStatType.bossDamagePercent => 7.0 * mult,
      ArtifactStatType.goldPercent => 9.0 * mult,
      ArtifactStatType.materialDropPercent => 6.0 * mult,
      ArtifactStatType.artifactDropPercent => 1.2 * mult,
    };

    // Round cleanly to 2 decimals for deterministic serialization & display.
    final rounded = (rawValue * 100.0).round() / 100.0;
    return ArtifactStatRoll(type: type, value: math.max(0.01, rounded));
  }
}

/// Enhancement, salvage, and reforging rules for [ArtifactItem].
class ArtifactEnhancer {
  const ArtifactEnhancer._();

  /// Ink Dust cost to upgrade [item] from `item.enhanceLevel` to `+1`.
  ///
  /// Returns [BigNum.zero] once at [ArtifactItem.maxEnhanceLevel].
  static BigNum enhanceCost(ArtifactItem item) {
    if (item.isMaxEnhanced) {
      return BigNum.zero;
    }
    final level = math.max(0, item.enhanceLevel);
    final baseDust = 10.0 * item.rarity.scale;
    final cost = BigNum.powBase(1.18, level).scale(baseDust).floor();
    return cost < BigNum.one ? BigNum.one : cost;
  }

  /// Enhance level interval at which a random substat receives an upgrade roll.
  static const int substatBreakpointInterval = 5;

  /// Returns a new [ArtifactItem] enhanced by `+1`, capped at [ArtifactItem.maxEnhanceLevel].
  ///
  /// Whenever the new level hits a `+5` breakpoint (`+5, +10, ..., +50`), one
  /// random existing substat is upgraded with a fresh substat roll.
  static ArtifactItem enhance(ArtifactItem item, {math.Random? random}) {
    if (item.isMaxEnhanced) {
      return item;
    }
    final nextLevel = item.enhanceLevel + 1;
    var nextSubstats = item.substats;
    if (nextLevel % substatBreakpointInterval == 0 &&
        item.substats.isNotEmpty) {
      final rng =
          random ??
          math.Random(item.id.hashCode ^ (nextLevel * 31) ^ item.itemFloor);
      nextSubstats = _upgradeRandomSubstat(
        substats: item.substats,
        rarity: item.rarity,
        floor: item.itemFloor,
        random: rng,
      );
    }
    return item.copyWith(enhanceLevel: nextLevel, substats: nextSubstats);
  }

  static List<ArtifactStatRoll> _upgradeRandomSubstat({
    required List<ArtifactStatRoll> substats,
    required ArtifactRarity rarity,
    required int floor,
    required math.Random random,
  }) {
    final targetIdx = random.nextInt(substats.length);
    final target = substats[targetIdx];
    final bonusRoll = ArtifactGenerator._rollStat(
      type: target.type,
      rarity: rarity,
      floor: floor,
      random: random,
      isMainStat: false,
    );
    final combined = ((target.value + bonusRoll.value) * 100.0).round() / 100.0;
    final updated = List<ArtifactStatRoll>.of(substats);
    updated[targetIdx] = ArtifactStatRoll(
      type: target.type,
      value: combined,
      upgradeCount: target.upgradeCount + 1,
    );
    return List<ArtifactStatRoll>.unmodifiable(updated);
  }

  /// Ink Dust and Reforge Stones yielded when salvaging [item].
  ///
  /// Starting at Floor 51+, salvage Ink Dust scales exponentially with item floor.
  static ({BigNum dust, int reforgeStones}) salvageReward(
    ArtifactItem item, {
    double yieldMultiplier = 1.0,
  }) {
    final safeMult = yieldMultiplier.isFinite && yieldMultiplier > 0.0
        ? yieldMultiplier
        : 1.0;
    final enhanceRefund = item.enhanceLevel * (item.rarity.tierIndex + 1) * 3;
    final rawDust = (item.rarity.salvageDust + enhanceRefund) * safeMult;
    final baseDust = BigNum.fromDouble(rawDust);
    final scaledDust = (baseDust * exponentialFloorBoost(item.itemFloor))
        .floor();
    final bonusStones = item.itemFloor >= kExponentialScalingFloor
        ? math.max(0, (item.itemFloor - 50) ~/ 30)
        : 0;
    return (
      dust: scaledDust < BigNum.one ? BigNum.one : scaledDust,
      reforgeStones:
          item.rarity.salvageReforgeStones +
          (item.rarity.salvageReforgeStones > 0 ? bonusStones : 0),
    );
  }

  /// Number of artifacts rolled on a successful drop (scales at Floor 51+).
  static int dropQuantityForFloor(int floor, {bool isBoss = false}) {
    if (floor < kExponentialScalingFloor) return 1;
    final extra = (floor - 50) ~/ (isBoss ? 20 : 40);
    return (1 + extra).clamp(1, isBoss ? 5 : 3);
  }

  /// Rerolls substats and unique effect on unlocked White/Black/Rainbow gear.
  ///
  /// Refuses locked or ineligible (Red..Violet) items by returning [item] unchanged.
  static ArtifactItem reforge(ArtifactItem item, math.Random random) {
    if (item.isLocked || !item.rarity.hasUniqueEffect || item.itemFloor < 1) {
      return item;
    }

    var newSubstats = ArtifactGenerator._rollSubstats(
      count: item.rarity.substatCount,
      excludedMain: item.mainStat.type,
      rarity: item.rarity,
      floor: item.itemFloor,
      random: random,
    );
    // Preserve earned +5 breakpoint substat upgrades across reforges.
    final breakpoints = item.enhanceLevel ~/ substatBreakpointInterval;
    for (var i = 0; i < breakpoints && newSubstats.isNotEmpty; i++) {
      newSubstats = _upgradeRandomSubstat(
        substats: newSubstats,
        rarity: item.rarity,
        floor: item.itemFloor,
        random: random,
      );
    }
    final newUnique =
        UniqueEffectId.values[random.nextInt(UniqueEffectId.values.length)];

    return item.copyWith(substats: newSubstats, uniqueEffect: newUnique);
  }
}
