import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/currencies.dart';
import '../domain/path_id.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    PlayerProfiles,
    PathMasteries,
    InventoryMaterials,
    DisciplineSockets,
    EquippedStrokes,
    ArtifactItems,
    BaseStatUpgrades,
    BossShrineUpgrades,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.inMemory({bool logStatements = false}) {
    return AppDatabase(NativeDatabase.memory(logStatements: logStatements));
  }

  static Future<AppDatabase> openLocal() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'aspilos.sqlite');
    return AppDatabase(NativeDatabase.createInBackground(File(dbPath)));
  }

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedInitialData();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(playerProfiles, playerProfiles.goldMantissa);
        await m.addColumn(playerProfiles, playerProfiles.goldExponent);
        await m.addColumn(playerProfiles, playerProfiles.inkDustMantissa);
        await m.addColumn(playerProfiles, playerProfiles.inkDustExponent);
        await m.addColumn(playerProfiles, playerProfiles.bossSeals);
        await m.addColumn(playerProfiles, playerProfiles.reforgeStones);
        await m.addColumn(playerProfiles, playerProfiles.autoSalvageRarity);
        await m.addColumn(playerProfiles, playerProfiles.tutorialCompleted);
        await m.createTable(artifactItems);
        await m.createTable(baseStatUpgrades);
        await m.createTable(bossShrineUpgrades);
        await seedInitialData();
      }
    },
  );

  /// Idempotently seeds the default profile, 6 Paths, 6 Materials, 5 Sockets,
  /// 6 Signature Brush stroke layers, 5 Base Stat upgrades, and 5 Boss Shrines.
  Future<void> seedInitialData({int? nowEpochMs}) async {
    final ts = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    await transaction(() async {
      await into(playerProfiles).insert(
        PlayerProfilesCompanion.insert(id: const Value(1), lastEpochMs: ts),
        mode: InsertMode.insertOrIgnore,
      );

      for (final path in PathId.values) {
        await into(pathMasteries).insert(
          PathMasteriesCompanion.insert(pathId: path.id),
          mode: InsertMode.insertOrIgnore,
        );
        await into(inventoryMaterials).insert(
          InventoryMaterialsCompanion.insert(materialId: path.materialId),
          mode: InsertMode.insertOrIgnore,
        );
        await into(equippedStrokes).insert(
          EquippedStrokesCompanion.insert(
            strokeId: path.strokeId,
            sourcePathId: path.id,
            drawOrder: path.defaultDrawOrder,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }

      for (var i = 0; i < kSocketUnlockFloors.length; i++) {
        await into(disciplineSockets).insert(
          DisciplineSocketsCompanion.insert(socketIndex: Value(i)),
          mode: InsertMode.insertOrIgnore,
        );
      }

      for (final stat in BaseStatType.values) {
        await into(baseStatUpgrades).insert(
          BaseStatUpgradesCompanion.insert(statId: stat.id),
          mode: InsertMode.insertOrIgnore,
        );
      }

      for (final shrine in ShrineType.values) {
        await into(bossShrineUpgrades).insert(
          BossShrineUpgradesCompanion.insert(shrineId: shrine.id),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<PlayerProfile> getProfile() {
    return (select(playerProfiles)..where((t) => t.id.equals(1))).getSingle();
  }

  Future<List<PathMastery>> getAllPaths() {
    return (select(
      pathMasteries,
    )..orderBy([(t) => OrderingTerm.asc(t.pathId)])).get();
  }

  Future<List<InventoryMaterial>> getAllMaterials() {
    return (select(
      inventoryMaterials,
    )..orderBy([(t) => OrderingTerm.asc(t.materialId)])).get();
  }

  Future<List<DisciplineSocket>> getAllSockets() {
    return (select(
      disciplineSockets,
    )..orderBy([(t) => OrderingTerm.asc(t.socketIndex)])).get();
  }

  Future<List<EquippedStroke>> getAllStrokes() {
    return (select(
      equippedStrokes,
    )..orderBy([(t) => OrderingTerm.asc(t.strokeId)])).get();
  }

  Future<List<ArtifactRecord>> getAllArtifactRows() {
    return (select(
      artifactItems,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<List<BaseStatUpgrade>> getAllBaseStats() {
    return (select(
      baseStatUpgrades,
    )..orderBy([(t) => OrderingTerm.asc(t.statId)])).get();
  }

  Future<List<BossShrineUpgrade>> getAllShrines() {
    return (select(
      bossShrineUpgrades,
    )..orderBy([(t) => OrderingTerm.asc(t.shrineId)])).get();
  }
}
