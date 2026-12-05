import 'package:drift/drift.dart';

/// Single-row global progression, currencies, preferences & offline cache (`id = 1`).
class PlayerProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get currentFloor => integer().withDefault(const Constant(1))();
  IntColumn get highestFloor => integer().withDefault(const Constant(1))();
  IntColumn get floorKills => integer().withDefault(const Constant(0))();
  BoolColumn get autoAdvance => boolean().withDefault(const Constant(true))();
  TextColumn get activePathId =>
      text().withDefault(const Constant('warrior'))();
  IntColumn get lastEpochMs => integer()();
  RealColumn get dpsCachedMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get dpsCachedExponent => integer().withDefault(const Constant(0))();
  RealColumn get expPerSecMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get expPerSecExponent => integer().withDefault(const Constant(0))();
  RealColumn get avgKillSeconds => real().withDefault(const Constant(2.0))();
  BoolColumn get reduceFlash => boolean().withDefault(const Constant(false))();
  BoolColumn get hapticsEnabled =>
      boolean().withDefault(const Constant(true))();
  TextColumn get themeMode => text().withDefault(const Constant('light'))();

  // v2.0 economy & onboarding columns
  RealColumn get goldMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get goldExponent => integer().withDefault(const Constant(0))();
  RealColumn get inkDustMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get inkDustExponent => integer().withDefault(const Constant(0))();
  IntColumn get bossSeals => integer().withDefault(const Constant(0))();
  IntColumn get reforgeStones => integer().withDefault(const Constant(0))();
  IntColumn get autoSalvageRarity =>
      integer().withDefault(const Constant(-1))();
  BoolColumn get tutorialCompleted =>
      boolean().withDefault(const Constant(false))();

  // v3.0 persisted control state columns
  TextColumn get specialtyBuyMode => text().withDefault(const Constant('x1'))();
  BoolColumn get autoUpgradeArtifacts =>
      boolean().withDefault(const Constant(false))();

  // v4.0 Global Character Level progression columns
  IntColumn get characterLevel => integer().withDefault(const Constant(1))();
  RealColumn get characterExpMantissa =>
      real().withDefault(const Constant(0.0))();
  IntColumn get characterExpExponent =>
      integer().withDefault(const Constant(0))();

  // v5.0 Gacha currencies & startup 1,000-pull milestone claim bitmask
  IntColumn get oracleInk => integer().withDefault(const Constant(0))();
  IntColumn get relicShards => integer().withDefault(const Constant(0))();
  IntColumn get claimedPullMilestonesMask =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mastered and in-progress Paths (12 Standard + 4 Myth Classes).
class PathMasteries extends Table {
  TextColumn get pathId => text()();
  IntColumn get currentLevel => integer().withDefault(const Constant(1))();
  RealColumn get expMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get expExponent => integer().withDefault(const Constant(0))();
  IntColumn get statLevel => integer().withDefault(const Constant(0))();
  BoolColumn get isMastered => boolean().withDefault(const Constant(false))();
  IntColumn get masteredAtEpochMs => integer().nullable()();
  // v5.0 Myth Class unlock & Genshin-style Constellation rank (0..6)
  BoolColumn get isUnlocked => boolean().withDefault(const Constant(true))();
  IntColumn get constellationLevel =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {pathId};
}

/// Dedicated Path material stockpiles (1:1 with Path).
class InventoryMaterials extends Table {
  TextColumn get materialId => text()();
  RealColumn get amountMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get amountExponent => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {materialId};
}

/// Discipline Sockets (5 rows, `socketIndex` 0..4).
class DisciplineSockets extends Table {
  IntColumn get socketIndex => integer()();
  TextColumn get equippedPathUltimate => text().nullable()();

  @override
  Set<Column> get primaryKey => {socketIndex};
}

/// Stickman visual layer wardrobe.
class EquippedStrokes extends Table {
  TextColumn get strokeId => text()();
  TextColumn get sourcePathId => text()();
  IntColumn get drawOrder => integer()();
  BoolColumn get isVisible => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {strokeId};
}

/// 5-piece class equipment artifacts (equipped or in 100-slot bag).
@DataClassName('ArtifactRecord')
class ArtifactItems extends Table {
  TextColumn get id => text()();
  TextColumn get setPathId => text()();
  TextColumn get slotId => text()();
  TextColumn get rarityId => text()();
  IntColumn get itemFloor => integer()();
  IntColumn get enhanceLevel => integer().withDefault(const Constant(0))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  TextColumn get equippedSlotId => text().nullable()();
  TextColumn get mainStatType => text()();
  RealColumn get mainStatValue => real()();
  TextColumn get substatsJson => text()();
  TextColumn get uniqueEffectId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Gold-funded universal base stat levels (`BaseStatType`).
class BaseStatUpgrades extends Table {
  TextColumn get statId => text()();
  IntColumn get level => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {statId};
}

/// Boss Seal-funded permanent account shrines (`ShrineType`).
class BossShrineUpgrades extends Table {
  TextColumn get shrineId => text()();
  IntColumn get level => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {shrineId};
}

/// Persisted pity & 50/50 guarantee state per gacha banner (`v5.0`).
@DataClassName('GachaBannerRecord')
class GachaBannerStates extends Table {
  TextColumn get bannerId => text()();
  IntColumn get pityCount => integer().withDefault(const Constant(0))();
  IntColumn get totalPulls => integer().withDefault(const Constant(0))();
  BoolColumn get guaranteedFeatured =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {bannerId};
}

/// Permanent, zero-gate, 100% offline Grand Trials (60s infinite-HP DPS checks).
@DataClassName('GrandTrialRow')
class GrandTrials extends Table {
  TextColumn get trialId => text()();
  TextColumn get displayName => text()();
  IntColumn get highestTierCleared =>
      integer().withDefault(const Constant(0))();
  RealColumn get bestDamageMantissa =>
      real().withDefault(const Constant(0.0))();
  IntColumn get bestDamageExponent =>
      integer().withDefault(const Constant(0))();
  RealColumn get fastestClearSeconds => real().nullable()();
  DateTimeColumn get firstClearedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {trialId};
}

/// Single-row offline Scribe identity, active title, Hanko radical, and peak DPS.
@DataClassName('ScribeProfileRow')
class ScribeProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get username => text()
      .withLength(min: 1, max: 24)
      .withDefault(const Constant('Scribe'))();
  TextColumn get activeTitle =>
      text().withDefault(const Constant('The Spotless'))();
  TextColumn get hankoRadical => text().withDefault(const Constant('一'))();
  IntColumn get peakDpsExponent => integer().withDefault(const Constant(0))();
  RealColumn get peakDpsMantissa => real().withDefault(const Constant(0.0))();
}

/// Unlockable offline milestone titles for the Scribe Profile.
@DataClassName('ScribeMilestoneTitleRow')
class ScribeMilestoneTitles extends Table {
  TextColumn get titleKey => text()();
  TextColumn get displayTitle => text()();
  BoolColumn get isUnlocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {titleKey};
}
