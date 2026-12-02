import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedInitialData();
    },
  );

  /// Idempotently seeds the default profile, 6 Paths, 6 Materials, 5 Sockets,
  /// and 6 Signature Brush stroke layers.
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
}
