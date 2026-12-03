import 'dart:math' as math;

import 'artifact.dart';
import 'bignum.dart';
import 'path_id.dart';

/// Pull costs and pity constants for ÁSPILOS dual-banner gacha.
const int kMythPullCost = 100;
const int kMythTenPullCost = 1000;
const int kArtifactPullCost = 25;
const int kArtifactTenPullCost = 250;

const int kGachaSoftPityStart = 35;
const int kGachaHardPity = 50;
const double kGachaBaseHighTierRate = 0.02;
const double kGachaSoftPityStep = 0.065;
const int kMaxConstellationLevel = 6;

/// Startup "1,000 Pulls" milestone floors: 200 pulls each at Floors 10..50.
const List<int> kStartupPullMilestoneFloors = <int>[10, 20, 30, 40, 50];
const int kStartupPullsPerMilestone = 200;
const int kStartupOracleInkPerMilestone =
    kStartupPullsPerMilestone * kMythPullCost;

/// Constellation multiplier on a Path's Specialty scaling (`C0` = 1.0x, `C6` = 2.15x).
double constellationSpecialtyMultiplier(int constellationLevel) {
  final c = constellationLevel.clamp(0, kMaxConstellationLevel);
  return 1.0 + (c * 0.15) + (c >= kMaxConstellationLevel ? 0.25 : 0.0);
}

/// Constellation DPS multiplier while playing that Path (`C0` = 1.0x, `C6` = 1.40x).
double constellationDpsMultiplier(int constellationLevel) {
  final c = constellationLevel.clamp(0, kMaxConstellationLevel);
  return 1.0 + (c * 0.05) + (c >= kMaxConstellationLevel ? 0.10 : 0.0);
}

enum GachaBannerId {
  mythClass(id: 'myth_class', displayName: 'Mythic Altar'),
  artifactSummon(id: 'artifact_summon', displayName: 'Relic Forge');

  const GachaBannerId({required this.id, required this.displayName});

  final String id;
  final String displayName;
}

GachaBannerId? gachaBannerIdFromString(String? id) {
  if (id == null) return null;
  for (final value in GachaBannerId.values) {
    if (value.id == id || value.name == id) return value;
  }
  return null;
}

/// Persisted pity & 50/50 guarantee tracker for a single gacha banner.
class GachaBannerState {
  const GachaBannerState({
    required this.bannerId,
    this.pityCount = 0,
    this.totalPulls = 0,
    this.guaranteedFeatured = false,
  });

  final GachaBannerId bannerId;
  final int pityCount;
  final int totalPulls;
  final bool guaranteedFeatured;

  GachaBannerState copyWith({
    int? pityCount,
    int? totalPulls,
    bool? guaranteedFeatured,
  }) {
    return GachaBannerState(
      bannerId: bannerId,
      pityCount: pityCount ?? this.pityCount,
      totalPulls: totalPulls ?? this.totalPulls,
      guaranteedFeatured: guaranteedFeatured ?? this.guaranteedFeatured,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'bannerId': bannerId.id,
    'pityCount': pityCount,
    'totalPulls': totalPulls,
    'guaranteedFeatured': guaranteedFeatured,
  };

  factory GachaBannerState.fromJson(Map<String, dynamic> json) {
    final banner =
        gachaBannerIdFromString(json['bannerId'] as String?) ??
        GachaBannerId.mythClass;
    return GachaBannerState(
      bannerId: banner,
      pityCount: math.max(0, (json['pityCount'] as num?)?.toInt() ?? 0),
      totalPulls: math.max(0, (json['totalPulls'] as num?)?.toInt() ?? 0),
      guaranteedFeatured: json['guaranteedFeatured'] == true,
    );
  }
}

const Map<GachaBannerId, GachaBannerState> kDefaultGachaBanners =
    <GachaBannerId, GachaBannerState>{
      GachaBannerId.mythClass: GachaBannerState(
        bannerId: GachaBannerId.mythClass,
      ),
      GachaBannerId.artifactSummon: GachaBannerState(
        bannerId: GachaBannerId.artifactSummon,
      ),
    };

enum GachaOutcomeTier { common, rare, standardClass, mythClass }

/// Single item/class result from a gacha pull.
class GachaPullEntry {
  const GachaPullEntry({
    required this.bannerId,
    required this.tier,
    required this.label,
    required this.subtitle,
    this.pathId,
    this.wasNewUnlock = false,
    this.newConstellationLevel = 0,
    this.overflowRefundInk = 0,
    this.overflowRefundReforgeStones = 0,
    this.artifact,
    this.bonusGold = BigNum.zero,
    this.bonusInkDust = BigNum.zero,
    this.bonusBossSeals = 0,
    this.bonusReforgeStones = 0,
  });

  final GachaBannerId bannerId;
  final GachaOutcomeTier tier;
  final String label;
  final String subtitle;

  final PathId? pathId;
  final bool wasNewUnlock;
  final int newConstellationLevel;
  final int overflowRefundInk;
  final int overflowRefundReforgeStones;

  final ArtifactItem? artifact;

  final BigNum bonusGold;
  final BigNum bonusInkDust;
  final int bonusBossSeals;
  final int bonusReforgeStones;
}

/// Output of a `1x` or `10x` gacha roll batch.
class GachaPullBatchResult {
  const GachaPullBatchResult({
    required this.bannerId,
    required this.entries,
    required this.updatedBannerState,
    required this.highestTier,
    this.highestArtifactRarity,
    required this.nextArtifactSeq,
  });

  final GachaBannerId bannerId;
  final List<GachaPullEntry> entries;
  final GachaBannerState updatedBannerState;
  final GachaOutcomeTier highestTier;
  final ArtifactRarity? highestArtifactRarity;
  final int nextArtifactSeq;
}

/// Pure, deterministic gacha engine supporting 35 soft / 50 hard pity and 50/50 guarantees.
class GachaEngine {
  const GachaEngine._();

  /// Probability of hitting the top tier on the [nextPityCount]-th pull (1-indexed).
  static double highTierProbability(int nextPityCount) {
    if (nextPityCount >= kGachaHardPity) return 1.0;
    if (nextPityCount >= kGachaSoftPityStart) {
      final steps = nextPityCount - kGachaSoftPityStart + 1;
      return math.min(1.0, kGachaBaseHighTierRate + steps * kGachaSoftPityStep);
    }
    return kGachaBaseHighTierRate;
  }

  /// Executes [count] (`1` or `10`) pulls on the Mythic Altar (Class Banner).
  ///
  /// [unlockedPaths] and [constellations] are read-only snapshots of current
  /// ownership; this method tracks intra-batch unlocks/constellations locally
  /// so multi-pulls chain `Unlock → C1 → C2` accurately.
  static GachaPullBatchResult rollMythBanner({
    required int count,
    required GachaBannerState bannerState,
    required Map<PathId, bool> unlockedPaths,
    required Map<PathId, int> constellations,
    required int highestFloor,
    required math.Random random,
    required int nextArtifactSeq,
  }) {
    final safeCount = count == 10 ? 10 : 1;
    var pity = bannerState.pityCount;
    var totalPulls = bannerState.totalPulls;
    var guaranteed = bannerState.guaranteedFeatured;

    final simUnlocked = Map<PathId, bool>.of(unlockedPaths);
    final simConstellations = Map<PathId, int>.of(constellations);
    final mythPool = PathId.mythicPaths;
    final stdPool = PathId.standardPaths;

    final entries = <GachaPullEntry>[];
    var highestTier = GachaOutcomeTier.common;

    for (var i = 0; i < safeCount; i++) {
      pity += 1;
      totalPulls += 1;
      final hitClass = random.nextDouble() < highTierProbability(pity);

      if (hitClass) {
        pity = 0;
        final winMyth = guaranteed || random.nextBool();
        PathId pulled;
        if (winMyth) {
          guaranteed = false;
          // Prefer unowned Myth Classes first until all are unlocked.
          final unowned = mythPool
              .where((p) => !(simUnlocked[p] ?? false))
              .toList(growable: false);
          final candidates = unowned.isNotEmpty ? unowned : mythPool;
          pulled = candidates[random.nextInt(candidates.length)];
        } else {
          guaranteed = true;
          pulled = stdPool[random.nextInt(stdPool.length)];
        }

        final alreadyUnlocked = simUnlocked[pulled] ?? !pulled.isMythic;
        final curC = simConstellations[pulled] ?? 0;
        var wasNew = false;
        var nextC = curC;
        var refundInk = 0;
        var refundStones = 0;

        if (!alreadyUnlocked) {
          simUnlocked[pulled] = true;
          wasNew = true;
          nextC = 0;
        } else if (curC < kMaxConstellationLevel) {
          nextC = curC + 1;
          simConstellations[pulled] = nextC;
        } else {
          refundInk = kMythPullCost ~/ 2;
          refundStones = 3;
        }

        final tier = winMyth
            ? GachaOutcomeTier.mythClass
            : GachaOutcomeTier.standardClass;
        if (tier.index > highestTier.index) {
          highestTier = tier;
        }

        final subtitle = wasNew
            ? 'MYTH UNLOCKED · C0'
            : (refundInk > 0
                  ? 'MAX C6 · +$refundStones Reforge, +$refundInk Ink'
                  : (winMyth
                        ? 'MYTH CONSTELLATION · C$nextC'
                        : '50/50 STANDARD · C$nextC'));

        entries.add(
          GachaPullEntry(
            bannerId: GachaBannerId.mythClass,
            tier: tier,
            label: pulled.displayName,
            subtitle: subtitle,
            pathId: pulled,
            wasNewUnlock: wasNew,
            newConstellationLevel: nextC,
            overflowRefundInk: refundInk,
            overflowRefundReforgeStones: refundStones,
          ),
        );
      } else {
        // Non-class progression bundle scaled by highestFloor.
        final roll = random.nextDouble();
        final floorScale = math.max(1, highestFloor);
        if (roll < 0.08) {
          if (GachaOutcomeTier.rare.index > highestTier.index) {
            highestTier = GachaOutcomeTier.rare;
          }
          entries.add(
            const GachaPullEntry(
              bannerId: GachaBannerId.mythClass,
              tier: GachaOutcomeTier.rare,
              label: 'Reforge Stone ×2',
              subtitle: 'Mythic Altar Spoils',
              bonusReforgeStones: 2,
            ),
          );
        } else if (roll < 0.18) {
          if (GachaOutcomeTier.rare.index > highestTier.index) {
            highestTier = GachaOutcomeTier.rare;
          }
          entries.add(
            const GachaPullEntry(
              bannerId: GachaBannerId.mythClass,
              tier: GachaOutcomeTier.rare,
              label: 'Boss Seal ×2',
              subtitle: 'Mythic Altar Spoils',
              bonusBossSeals: 2,
            ),
          );
        } else if (roll < 0.58) {
          final dust = BigNum.fromDouble(120.0 * floorScale).floor();
          entries.add(
            GachaPullEntry(
              bannerId: GachaBannerId.mythClass,
              tier: GachaOutcomeTier.common,
              label: 'Ink Dust ×${dust.formatCompact()}',
              subtitle: 'Enhancement Fuel',
              bonusInkDust: dust,
            ),
          );
        } else {
          final gold = BigNum.fromDouble(250.0 * floorScale).floor();
          entries.add(
            GachaPullEntry(
              bannerId: GachaBannerId.mythClass,
              tier: GachaOutcomeTier.common,
              label: 'Gold ×${gold.formatCompact()}',
              subtitle: 'Treasury Spoils',
              bonusGold: gold,
            ),
          );
        }
      }
    }

    return GachaPullBatchResult(
      bannerId: GachaBannerId.mythClass,
      entries: List<GachaPullEntry>.unmodifiable(entries),
      updatedBannerState: GachaBannerState(
        bannerId: GachaBannerId.mythClass,
        pityCount: pity,
        totalPulls: totalPulls,
        guaranteedFeatured: guaranteed,
      ),
      highestTier: highestTier,
      nextArtifactSeq: nextArtifactSeq,
    );
  }

  /// Executes [count] (`1` or `10`) pulls on the Relic Forge (Artifact Banner).
  ///
  /// Drops class-locked artifacts for [activePath] gated by [highestFloor],
  /// with soft pity at 35, hard pity at 50 for the highest unlocked rarity,
  /// and a 10-pull guarantee of at least one top-2 unlocked rarity.
  static GachaPullBatchResult rollArtifactBanner({
    required int count,
    required GachaBannerState bannerState,
    required PathId activePath,
    required int highestFloor,
    required int startArtifactSeq,
    required math.Random random,
  }) {
    final safeCount = count == 10 ? 10 : 1;
    final safeFloor = math.max(1, highestFloor);
    final eligible = eligibleRaritiesForFloor(safeFloor);
    final topRarity = eligible.last;
    final elevatedRarity = eligible.length >= 2
        ? eligible[eligible.length - 2]
        : topRarity;

    var pity = bannerState.pityCount;
    var totalPulls = bannerState.totalPulls;
    var seq = startArtifactSeq;

    final items = <ArtifactItem>[];
    var hitElevated = false;

    for (var i = 0; i < safeCount; i++) {
      pity += 1;
      totalPulls += 1;
      seq += 1;

      final forceTop = random.nextDouble() < highTierProbability(pity);
      final ArtifactItem rolled;
      if (forceTop) {
        rolled = ArtifactGenerator.rollWithRarity(
          floor: safeFloor,
          rarity: topRarity,
          setPath: activePath,
          random: random,
          id: 'gacha_art_$seq',
        );
      } else {
        rolled = ArtifactGenerator.rollFromFloor(
          floor: safeFloor,
          setPath: activePath,
          random: random,
          id: 'gacha_art_$seq',
        );
      }

      if (rolled.rarity == topRarity) {
        pity = 0;
      }
      if (rolled.rarity.tierIndex >= elevatedRarity.tierIndex) {
        hitElevated = true;
      }
      items.add(rolled);
    }

    // 10x pull guarantee: at least 1 piece in the top-2 unlocked rarities.
    if (safeCount == 10 && !hitElevated && items.isNotEmpty) {
      seq += 1;
      final guaranteedItem = ArtifactGenerator.rollWithRarity(
        floor: safeFloor,
        rarity: elevatedRarity,
        setPath: activePath,
        random: random,
        id: 'gacha_art_$seq',
      );
      items[items.length - 1] = guaranteedItem;
      if (guaranteedItem.rarity == topRarity) {
        pity = 0;
      }
    }

    ArtifactRarity highestRarity = items.first.rarity;
    final entries = <GachaPullEntry>[];
    var highestTier = GachaOutcomeTier.common;

    for (final item in items) {
      if (item.rarity.tierIndex > highestRarity.tierIndex) {
        highestRarity = item.rarity;
      }
      final tier = item.rarity == topRarity
          ? GachaOutcomeTier.mythClass
          : (item.rarity.tierIndex >= elevatedRarity.tierIndex
                ? GachaOutcomeTier.rare
                : GachaOutcomeTier.common);
      if (tier.index > highestTier.index) {
        highestTier = tier;
      }
      entries.add(
        GachaPullEntry(
          bannerId: GachaBannerId.artifactSummon,
          tier: tier,
          label: '${item.rarity.displayName} ${item.slot.displayName}',
          subtitle: '${item.mainStat.type.displayName} · F${item.itemFloor}',
          artifact: item,
        ),
      );
    }

    return GachaPullBatchResult(
      bannerId: GachaBannerId.artifactSummon,
      entries: List<GachaPullEntry>.unmodifiable(entries),
      updatedBannerState: GachaBannerState(
        bannerId: GachaBannerId.artifactSummon,
        pityCount: pity,
        totalPulls: totalPulls,
        guaranteedFeatured: false,
      ),
      highestTier: highestTier,
      highestArtifactRarity: highestRarity,
      nextArtifactSeq: seq,
    );
  }
}
