import 'package:drift/drift.dart';

/// Single-row global progression & offline projection cache (`id = 1`).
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

  @override
  Set<Column> get primaryKey => {id};
}

/// Mastered and in-progress Paths (seeded with all 6 launch Paths).
class PathMasteries extends Table {
  TextColumn get pathId => text()();
  IntColumn get currentLevel => integer().withDefault(const Constant(1))();
  RealColumn get expMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get expExponent => integer().withDefault(const Constant(0))();
  IntColumn get statLevel => integer().withDefault(const Constant(0))();
  BoolColumn get isMastered => boolean().withDefault(const Constant(false))();
  IntColumn get masteredAtEpochMs => integer().nullable()();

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
