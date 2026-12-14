import 'artifact.dart';
import 'bignum.dart';
import 'currencies.dart';
import 'floating_damage_number.dart';
import 'formulas.dart';
import 'gacha.dart';
import 'grand_trial.dart';
import 'journal.dart';
import 'path_id.dart';
import 'scribe_profile.dart';

const int kMaxCombatLogEntries = 40;
const int kMaxFloatingDamages = 16;

enum StatBuyMode { x1, x10, max }

StatBuyMode? statBuyModeFromString(String? id) {
  if (id == null) return null;
  for (final value in StatBuyMode.values) {
    if (value.name == id) return value;
  }
  return null;
}

const Map<ArtifactSlot, ArtifactItem?> kEmptyArtifactLoadout =
    <ArtifactSlot, ArtifactItem?>{
      ArtifactSlot.weapon: null,
      ArtifactSlot.inkstone: null,
      ArtifactSlot.seal: null,
      ArtifactSlot.scroll: null,
      ArtifactSlot.mantle: null,
    };

const Map<PathId, Map<ArtifactSlot, ArtifactItem?>>
kEmptyEquippedArtifactsByPath = <PathId, Map<ArtifactSlot, ArtifactItem?>>{
  PathId.warrior: kEmptyArtifactLoadout,
  PathId.mage: kEmptyArtifactLoadout,
  PathId.rogue: kEmptyArtifactLoadout,
  PathId.scribe: kEmptyArtifactLoadout,
  PathId.cook: kEmptyArtifactLoadout,
  PathId.blacksmith: kEmptyArtifactLoadout,
  PathId.archer: kEmptyArtifactLoadout,
  PathId.monk: kEmptyArtifactLoadout,
  PathId.alchemist: kEmptyArtifactLoadout,
  PathId.puppeteer: kEmptyArtifactLoadout,
  PathId.merchant: kEmptyArtifactLoadout,
  PathId.astronomer: kEmptyArtifactLoadout,
  PathId.musashi: kEmptyArtifactLoadout,
  PathId.arthur: kEmptyArtifactLoadout,
  PathId.sunWukong: kEmptyArtifactLoadout,
  PathId.joan: kEmptyArtifactLoadout,
  PathId.nezha: kEmptyArtifactLoadout,
  PathId.gilgamesh: kEmptyArtifactLoadout,
  PathId.susanoo: kEmptyArtifactLoadout,
  PathId.anubis: kEmptyArtifactLoadout,
  PathId.athena: kEmptyArtifactLoadout,
  PathId.cuChulainn: kEmptyArtifactLoadout,
  PathId.tesla: kEmptyArtifactLoadout,
  PathId.daVinci: kEmptyArtifactLoadout,
  PathId.simoHayha: kEmptyArtifactLoadout,
  PathId.bruceLee: kEmptyArtifactLoadout,
  PathId.huaMulan: kEmptyArtifactLoadout,
  PathId.genghisKhan: kEmptyArtifactLoadout,
  PathId.mahoraga: kEmptyArtifactLoadout,
  PathId.sukuna: kEmptyArtifactLoadout,
  PathId.gojo: kEmptyArtifactLoadout,
  PathId.nanami: kEmptyArtifactLoadout,
  PathId.frieren: kEmptyArtifactLoadout,
  PathId.stark: kEmptyArtifactLoadout,
  PathId.himmel: kEmptyArtifactLoadout,
};

enum LogTag { hit, crit, dot, exec, kill, boss, mastery, warning }

class CombatLogEntry {
  const CombatLogEntry({
    required this.tag,
    required this.message,
    required this.tick,
  });

  final LogTag tag;
  final String message;
  final int tick;
}

class PathProgressState {
  const PathProgressState({
    required this.pathId,
    required this.level,
    required this.exp,
    required this.statLevel,
    required this.isMastered,
    this.masteredAtEpochMs,
    bool? isUnlocked,
    this.constellationLevel = 0,
    // ignore: prefer_initializing_formals
  }) : _isUnlocked = isUnlocked;

  final PathId pathId;
  final int level;
  final BigNum exp;
  final int statLevel;
  final bool isMastered;
  final int? masteredAtEpochMs;
  final bool? _isUnlocked;
  final int constellationLevel;

  bool get isUnlocked => _isUnlocked ?? !pathId.isMythic;

  PathProgressState copyWith({
    int? level,
    BigNum? exp,
    int? statLevel,
    bool? isMastered,
    int? masteredAtEpochMs,
    bool clearMasteredAt = false,
    bool? isUnlocked,
    int? constellationLevel,
  }) {
    return PathProgressState(
      pathId: pathId,
      level: level ?? this.level,
      exp: exp ?? this.exp,
      statLevel: statLevel ?? this.statLevel,
      isMastered: isMastered ?? this.isMastered,
      masteredAtEpochMs: clearMasteredAt
          ? null
          : (masteredAtEpochMs ?? this.masteredAtEpochMs),
      isUnlocked: isUnlocked ?? this.isUnlocked,
      constellationLevel: constellationLevel ?? this.constellationLevel,
    );
  }
}

class StrokeLayerState {
  const StrokeLayerState({
    required this.strokeId,
    required this.sourcePath,
    required this.drawOrder,
    required this.isVisible,
  });

  final String strokeId;
  final PathId sourcePath;
  final int drawOrder;
  final bool isVisible;

  StrokeLayerState copyWith({int? drawOrder, bool? isVisible}) {
    return StrokeLayerState(
      strokeId: strokeId,
      sourcePath: sourcePath,
      drawOrder: drawOrder ?? this.drawOrder,
      isVisible: isVisible ?? this.isVisible,
    );
  }
}

/// Complete immutable snapshot of progression, 5 currencies, 5-piece artifacts,
/// loadout, preferences, and live 20 Hz combat simulation state (`specs.md §4–§5`).
class CombatState {
  CombatState({
    required this.currentFloor,
    required this.highestFloor,
    required this.floorKills,
    required this.autoAdvance,
    required this.activePath,
    required this.lastEpochMs,
    required this.paths,
    required this.materials,
    required this.sockets,
    required this.strokes,
    required this.reduceFlash,
    required this.hapticsEnabled,
    required this.themeMode,
    required this.enemyMaxHp,
    required this.enemyCurrentHp,
    required this.isBossEncounter,
    required this.bossTimerRemaining,
    required this.bossElapsedSeconds,
    required this.floorCombatSeconds,
    required this.attackAccumulator,
    required this.dotAccumulator,
    required this.dotActive,
    required this.hitCounter,
    required this.cookRampStacks,
    required this.tickCount,
    required this.lastCritTick,
    required this.combatLog,
    this.gold = BigNum.zero,
    this.inkDust = BigNum.zero,
    this.bossSeals = 0,
    this.reforgeStones = 0,
    this.oracleInk = 0,
    this.relicShards = 0,
    this.claimedPullMilestonesMask = 0,
    this.gachaBanners = kDefaultGachaBanners,
    this.autoSalvageRarity = -1,
    this.autoUpgradeArtifacts = false,
    this.specialtyBuyMode = StatBuyMode.x1,
    this.tutorialCompleted = false,
    this.characterLevel = 1,
    this.characterExp = BigNum.zero,
    this.skillCooldownRemaining = 0.0,
    this.ultimateTimerAccumulator = 0.0,
    this.summonAccumulator = 0.0,
    this.lastTriggeredUltimate,
    this.lastUltimateTick = -1,
    this.baseStatLevels = const <BaseStatType, int>{
      BaseStatType.strike: 0,
      BaseStatType.attackSpeed: 0,
      BaseStatType.critChance: 0,
      BaseStatType.critMultiplier: 0,
      BaseStatType.goldGain: 0,
    },
    this.shrineLevels = const <ShrineType, int>{
      ShrineType.artifactDrop: 0,
      ShrineType.bossTimer: 0,
      ShrineType.offlineCap: 0,
      ShrineType.goldMultiplier: 0,
      ShrineType.salvageYield: 0,
      ShrineType.strikeAmplifier: 0,
      ShrineType.bossSlayer: 0,
      ShrineType.critPower: 0,
      ShrineType.materialHarvest: 0,
    },
    this.equippedArtifactsByPath = kEmptyEquippedArtifactsByPath,
    this.artifactBag = const <ArtifactItem>[],
    this.floatingDamages = const <FloatingDamageNumber>[],
    this.enemyDeathProgress = 0.0,
    this.hitShakeIntensity = 0.0,
    this.overResonanceRemaining = 0.0,
    this.inkTension = 0.0,
    this.grandTrials = const <GrandTrialId, GrandTrialRecordState>{},
    this.activeGrandTrial,
    this.lastGrandTrialResult,
    this.defeatedBoss = false,
    this.journal = const Journal(),
    this.scribeProfile = const ScribeProfileState(),
    this.nextArtifactSeq = 1,
    this.nextDamageSeq = 1,
  });

  factory CombatState.initial({int? nowEpochMs}) {
    final ts = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final floor1Hp = mobHealth(1);
    return CombatState(
      currentFloor: 1,
      highestFloor: 1,
      floorKills: 0,
      autoAdvance: true,
      activePath: PathId.warrior,
      lastEpochMs: ts,
      paths: Map<PathId, PathProgressState>.unmodifiable(
        <PathId, PathProgressState>{
          for (final p in PathId.values)
            p: PathProgressState(
              pathId: p,
              level: 1,
              exp: BigNum.zero,
              statLevel: 0,
              isMastered: false,
            ),
        },
      ),
      materials: Map<String, BigNum>.unmodifiable(<String, BigNum>{
        for (final p in PathId.values) p.materialId: BigNum.zero,
      }),
      sockets: List<PathId?>.unmodifiable(
        List<PathId?>.filled(kDisciplineSocketCount, null),
      ),
      strokes: List<StrokeLayerState>.unmodifiable(<StrokeLayerState>[
        for (final p in PathId.values)
          StrokeLayerState(
            strokeId: p.strokeId,
            sourcePath: p,
            drawOrder: p.defaultDrawOrder,
            isVisible: true,
          ),
      ]),
      reduceFlash: false,
      hapticsEnabled: true,
      themeMode: 'light',
      enemyMaxHp: floor1Hp,
      enemyCurrentHp: floor1Hp,
      isBossEncounter: false,
      bossTimerRemaining: 0.0,
      bossElapsedSeconds: 0.0,
      floorCombatSeconds: 0.0,
      attackAccumulator: 0.0,
      dotAccumulator: 0.0,
      dotActive: false,
      hitCounter: 0,
      cookRampStacks: 0,
      tickCount: 0,
      lastCritTick: -1,
      combatLog: const <CombatLogEntry>[],
      grandTrials: Map<GrandTrialId, GrandTrialRecordState>.unmodifiable(
        <GrandTrialId, GrandTrialRecordState>{
          for (final t in GrandTrialId.values)
            t: GrandTrialRecordState(trialId: t),
        },
      ),
      scribeProfile: ScribeProfileState.initial(),
    );
  }

  final int currentFloor;
  final int highestFloor;
  final int floorKills;
  final bool autoAdvance;
  final PathId activePath;
  final int lastEpochMs;
  final Map<PathId, PathProgressState> paths;
  final Map<String, BigNum> materials;
  final List<PathId?> sockets;
  final List<StrokeLayerState> strokes;
  final bool reduceFlash;
  final bool hapticsEnabled;
  final String themeMode;

  final BigNum gold;
  final BigNum inkDust;
  final int bossSeals;
  final int reforgeStones;
  final int oracleInk;
  final int relicShards;
  final int claimedPullMilestonesMask;
  final Map<GachaBannerId, GachaBannerState> gachaBanners;
  final int autoSalvageRarity;
  final bool autoUpgradeArtifacts;
  final StatBuyMode specialtyBuyMode;
  final bool tutorialCompleted;
  final int characterLevel;
  final BigNum characterExp;
  final double skillCooldownRemaining;
  final double ultimateTimerAccumulator;
  final double summonAccumulator;
  final PathId? lastTriggeredUltimate;
  final int lastUltimateTick;
  final Map<BaseStatType, int> baseStatLevels;
  final Map<ShrineType, int> shrineLevels;
  final Map<PathId, Map<ArtifactSlot, ArtifactItem?>> equippedArtifactsByPath;
  final List<ArtifactItem> artifactBag;

  final BigNum enemyMaxHp;
  final BigNum enemyCurrentHp;
  final bool isBossEncounter;
  final double bossTimerRemaining;
  final double bossElapsedSeconds;
  final double floorCombatSeconds;
  final double attackAccumulator;
  final double dotAccumulator;
  final bool dotActive;
  final int hitCounter;
  final int cookRampStacks;
  final int tickCount;
  final int lastCritTick;
  final List<CombatLogEntry> combatLog;
  final List<FloatingDamageNumber> floatingDamages;
  final double enemyDeathProgress;
  final double hitShakeIntensity;
  final double overResonanceRemaining;
  final double inkTension;
  final Map<GrandTrialId, GrandTrialRecordState> grandTrials;
  final ActiveGrandTrialState? activeGrandTrial;
  final GrandTrialRunResult? lastGrandTrialResult;
  final bool defeatedBoss;
  final Journal journal;
  bool get isRareElite => isElite && currentFloor % 21 == 0;
  bool get isElite =>
      !isBossEncounter &&
      currentFloor >= 3 &&
      currentFloor % 3 == 0 &&
      floorKills == 7;
  final ScribeProfileState scribeProfile;
  final int nextArtifactSeq;
  final int nextDamageSeq;
  PlayerStatSummary? _cachedStatSummary;

  bool get isInGrandTrial => activeGrandTrial != null;

  bool get isOverResonant => overResonanceRemaining > 0.0;

  Map<PathId, int> get constellationLevels => <PathId, int>{
    for (final entry in paths.entries)
      entry.key: entry.value.constellationLevel,
  };

  /// Bonus Discipline Sockets unlocked via C6 Constellations.
  int get bonusSocketCount => constellationBonusSockets(constellationLevels);

  int get masteredCount => paths.values.where((p) => p.isMastered).length;

  /// Cumulative level-ups from Global Character Level (`characterLevel - 1`),
  /// or legacy Path level-up sum when `characterLevel == 1` in older fixtures.
  int get totalPathLevelUps => characterLevel > 1
      ? characterLevel - 1
      : paths.values.fold<int>(0, (sum, p) => sum + (p.level - 1));

  /// Map of all mastered Paths (`Lv. 100`) to their permanently global `statLevel`.
  Map<PathId, int> get masteredStatLevels => <PathId, int>{
    for (final entry in paths.entries)
      if (entry.value.isMastered) entry.key: entry.value.statLevel,
  };

  /// Effective Specialty level for [pathId] (100% global once Lv. 100 Mastered).
  int effectiveStatLevel(PathId pathId) {
    final progress = paths[pathId];
    if (progress == null) return 0;
    if (activePath == pathId || progress.isMastered) {
      return progress.statLevel;
    }
    return 0;
  }

  /// True when Cook's Attack Cadence Ramp is active (playing Cook OR Cook Lv. 100).
  bool get isCookRampEnabled =>
      activePath == PathId.cook || (paths[PathId.cook]?.isMastered ?? false);

  Set<PathId> get equippedUltimates => sockets.whereType<PathId>().toSet();

  PathProgressState get activePathProgress => paths[activePath]!;

  BigNum get activeMaterialAmount =>
      materials[activePath.materialId] ?? BigNum.zero;

  /// Active Path's independent 5-slot equipment loadout.
  Map<ArtifactSlot, ArtifactItem?> get equippedArtifacts =>
      equippedArtifactsByPath[activePath] ?? kEmptyArtifactLoadout;

  /// All equipped artifacts across all 12 Path loadouts.
  Iterable<ArtifactItem> get allEquippedArtifacts => equippedArtifactsByPath
      .values
      .expand((loadout) => loadout.values)
      .whereType<ArtifactItem>();

  /// Unequipped bag artifacts belonging to the currently active Path.
  List<ArtifactItem> get activeClassBag => List<ArtifactItem>.unmodifiable(
    artifactBag.where((a) => a.setPath == activePath),
  );

  PlayerStatSummary get statSummary =>
      _cachedStatSummary ??= PlayerStatSummary.compute(
        characterLevel: characterLevel,
        totalPathLevelUps: totalPathLevelUps,
        baseStatLevels: baseStatLevels,
        shrineLevels: shrineLevels,
        equippedArtifacts: equippedArtifacts,
        masteredCount: masteredCount,
        activePath: activePath,
        activePathLevel: activePathProgress.level,
        activePathStatLevel: activePathProgress.statLevel,
        masteredStatLevels: masteredStatLevels,
        equippedUltimates: equippedUltimates,
        gold: gold,
        activeConstellationLevel: activePathProgress.constellationLevel,
        constellations: constellationLevels,
        codexGoldBonus: journal.eliteReward ? 0.05 : 0,
        codexMaterialBonus: journal.bossReward ? 0.05 : 0,
        hankoDoctrine: scribeProfile.doctrine,
      );

  /// True when startup 1,000-pull milestone [index] (0..4 → Floors 10..50) has been claimed.
  bool isPullMilestoneClaimed(int index) {
    if (index < 0 || index >= kStartupPullMilestoneFloors.length) return false;
    return (claimedPullMilestonesMask & (1 << index)) != 0;
  }

  /// True when startup 1,000-pull milestone [index] is unlocked and unclaimed.
  bool canClaimPullMilestone(int index) {
    if (index < 0 || index >= kStartupPullMilestoneFloors.length) return false;
    return highestFloor >= kStartupPullMilestoneFloors[index] &&
        !isPullMilestoneClaimed(index);
  }

  /// Blacksmith Masterwork Alloy cuts upgrade costs by 20% across all Paths.
  double get costMultiplier =>
      equippedUltimates.contains(PathId.blacksmith) ? 0.80 : 1.0;

  double get materialMultiplier => statSummary.materialMultiplier;

  double get goldMultiplier => statSummary.goldMultiplier;

  /// Boss armor shred from active or mastered Scribe (`-1.5%` per N), active
  /// Scribe Lv. 40 Redaction (`-10%`), or active/mastered Blacksmith (`-5%`).
  double get armorShred {
    var shred = 0.0;
    final scribeN = effectiveStatLevel(PathId.scribe);
    if (scribeN > 0) {
      shred += 0.015 * scribeN;
    }
    if (activePath == PathId.scribe && activePathProgress.level >= 40) {
      shred += 0.10;
    }
    if (activePath == PathId.blacksmith ||
        (paths[PathId.blacksmith]?.isMastered ?? false)) {
      shred += 0.05;
    }
    shred += scribeProfile.doctrine.armorShredBonus;
    return shred.clamp(0.0, 0.85);
  }

  /// Mastered & visible signature brush strokes ordered back-to-front by `drawOrder`.
  List<PathId> get visibleMasteredStrokes {
    final filtered =
        strokes
            .where(
              (s) => s.isVisible && (paths[s.sourcePath]?.isMastered ?? false),
            )
            .toList()
          ..sort((a, b) {
            final orderCmp = a.drawOrder.compareTo(b.drawOrder);
            if (orderCmp != 0) return orderCmp;
            return a.sourcePath.defaultDrawOrder.compareTo(
              b.sourcePath.defaultDrawOrder,
            );
          });
    return List<PathId>.unmodifiable(filtered.map((s) => s.sourcePath));
  }

  CombatState copyWith({
    int? currentFloor,
    int? highestFloor,
    int? floorKills,
    bool? autoAdvance,
    PathId? activePath,
    int? lastEpochMs,
    Map<PathId, PathProgressState>? paths,
    Map<String, BigNum>? materials,
    List<PathId?>? sockets,
    List<StrokeLayerState>? strokes,
    bool? reduceFlash,
    bool? hapticsEnabled,
    String? themeMode,
    BigNum? gold,
    BigNum? inkDust,
    int? bossSeals,
    int? reforgeStones,
    int? oracleInk,
    int? relicShards,
    int? claimedPullMilestonesMask,
    Map<GachaBannerId, GachaBannerState>? gachaBanners,
    int? autoSalvageRarity,
    bool? autoUpgradeArtifacts,
    StatBuyMode? specialtyBuyMode,
    bool? tutorialCompleted,
    int? characterLevel,
    BigNum? characterExp,
    double? skillCooldownRemaining,
    double? ultimateTimerAccumulator,
    double? summonAccumulator,
    PathId? lastTriggeredUltimate,
    int? lastUltimateTick,
    Map<BaseStatType, int>? baseStatLevels,
    Map<ShrineType, int>? shrineLevels,
    Map<PathId, Map<ArtifactSlot, ArtifactItem?>>? equippedArtifactsByPath,
    List<ArtifactItem>? artifactBag,
    BigNum? enemyMaxHp,
    BigNum? enemyCurrentHp,
    bool? isBossEncounter,
    double? bossTimerRemaining,
    double? bossElapsedSeconds,
    double? floorCombatSeconds,
    double? attackAccumulator,
    double? dotAccumulator,
    bool? dotActive,
    int? hitCounter,
    int? cookRampStacks,
    int? tickCount,
    int? lastCritTick,
    List<CombatLogEntry>? combatLog,
    List<FloatingDamageNumber>? floatingDamages,
    double? enemyDeathProgress,
    double? hitShakeIntensity,
    double? overResonanceRemaining,
    double? inkTension,
    Map<GrandTrialId, GrandTrialRecordState>? grandTrials,
    ActiveGrandTrialState? activeGrandTrial,
    bool clearActiveGrandTrial = false,
    GrandTrialRunResult? lastGrandTrialResult,
    bool clearLastGrandTrialResult = false,
    bool? defeatedBoss,
    Journal? journal,
    ScribeProfileState? scribeProfile,
    int? nextArtifactSeq,
    int? nextDamageSeq,
  }) {
    final statsUnchanged =
        (journal == null ||
            (journal.eliteReward == this.journal.eliteReward &&
                journal.bossReward == this.journal.bossReward)) &&
        activePath == null &&
        paths == null &&
        sockets == null &&
        baseStatLevels == null &&
        shrineLevels == null &&
        equippedArtifactsByPath == null &&
        characterLevel == null &&
        gold == null &&
        (scribeProfile == null ||
            scribeProfile.hankoRadical == this.scribeProfile.hankoRadical);
    return CombatState(
      currentFloor: currentFloor ?? this.currentFloor,
      highestFloor: highestFloor ?? this.highestFloor,
      floorKills: floorKills ?? this.floorKills,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      activePath: activePath ?? this.activePath,
      lastEpochMs: lastEpochMs ?? this.lastEpochMs,
      paths: paths ?? this.paths,
      materials: materials ?? this.materials,
      sockets: sockets ?? this.sockets,
      strokes: strokes ?? this.strokes,
      reduceFlash: reduceFlash ?? this.reduceFlash,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      themeMode: themeMode ?? this.themeMode,
      gold: gold ?? this.gold,
      inkDust: inkDust ?? this.inkDust,
      bossSeals: bossSeals ?? this.bossSeals,
      reforgeStones: reforgeStones ?? this.reforgeStones,
      oracleInk: oracleInk ?? this.oracleInk,
      relicShards: relicShards ?? this.relicShards,
      claimedPullMilestonesMask:
          claimedPullMilestonesMask ?? this.claimedPullMilestonesMask,
      gachaBanners: gachaBanners ?? this.gachaBanners,
      autoSalvageRarity: autoSalvageRarity ?? this.autoSalvageRarity,
      autoUpgradeArtifacts: autoUpgradeArtifacts ?? this.autoUpgradeArtifacts,
      specialtyBuyMode: specialtyBuyMode ?? this.specialtyBuyMode,
      tutorialCompleted: tutorialCompleted ?? this.tutorialCompleted,
      characterLevel: characterLevel ?? this.characterLevel,
      characterExp: characterExp ?? this.characterExp,
      skillCooldownRemaining:
          skillCooldownRemaining ?? this.skillCooldownRemaining,
      ultimateTimerAccumulator:
          ultimateTimerAccumulator ?? this.ultimateTimerAccumulator,
      summonAccumulator: summonAccumulator ?? this.summonAccumulator,
      lastTriggeredUltimate:
          lastTriggeredUltimate ?? this.lastTriggeredUltimate,
      lastUltimateTick: lastUltimateTick ?? this.lastUltimateTick,
      baseStatLevels: baseStatLevels ?? this.baseStatLevels,
      shrineLevels: shrineLevels ?? this.shrineLevels,
      equippedArtifactsByPath:
          equippedArtifactsByPath ?? this.equippedArtifactsByPath,
      artifactBag: artifactBag ?? this.artifactBag,
      enemyMaxHp: enemyMaxHp ?? this.enemyMaxHp,
      enemyCurrentHp: enemyCurrentHp ?? this.enemyCurrentHp,
      isBossEncounter: isBossEncounter ?? this.isBossEncounter,
      bossTimerRemaining: bossTimerRemaining ?? this.bossTimerRemaining,
      bossElapsedSeconds: bossElapsedSeconds ?? this.bossElapsedSeconds,
      floorCombatSeconds: floorCombatSeconds ?? this.floorCombatSeconds,
      attackAccumulator: attackAccumulator ?? this.attackAccumulator,
      dotAccumulator: dotAccumulator ?? this.dotAccumulator,
      dotActive: dotActive ?? this.dotActive,
      hitCounter: hitCounter ?? this.hitCounter,
      cookRampStacks: cookRampStacks ?? this.cookRampStacks,
      tickCount: tickCount ?? this.tickCount,
      lastCritTick: lastCritTick ?? this.lastCritTick,
      combatLog: combatLog ?? this.combatLog,
      floatingDamages: floatingDamages ?? this.floatingDamages,
      enemyDeathProgress: enemyDeathProgress ?? this.enemyDeathProgress,
      hitShakeIntensity: hitShakeIntensity ?? this.hitShakeIntensity,
      overResonanceRemaining:
          overResonanceRemaining ?? this.overResonanceRemaining,
      inkTension: inkTension ?? this.inkTension,
      grandTrials: grandTrials ?? this.grandTrials,
      activeGrandTrial: clearActiveGrandTrial
          ? null
          : (activeGrandTrial ?? this.activeGrandTrial),
      lastGrandTrialResult: clearLastGrandTrialResult
          ? null
          : (lastGrandTrialResult ?? this.lastGrandTrialResult),
      defeatedBoss: defeatedBoss ?? this.defeatedBoss,
      journal: journal ?? this.journal,
      scribeProfile: scribeProfile ?? this.scribeProfile,
      nextArtifactSeq: nextArtifactSeq ?? this.nextArtifactSeq,
      nextDamageSeq: nextDamageSeq ?? this.nextDamageSeq,
    ).._cachedStatSummary = statsUnchanged ? _cachedStatSummary : null;
  }
}
