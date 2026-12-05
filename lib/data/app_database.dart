import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/currencies.dart';
import '../domain/gacha.dart';
import '../domain/grand_trial.dart';
import '../domain/path_id.dart';
import '../domain/scribe_profile.dart';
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
    GachaBannerStates,
    GrandTrials,
    ScribeProfiles,
    ScribeMilestoneTitles,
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
  int get schemaVersion => 6;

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
      }
      if (from < 3) {
        await m.addColumn(playerProfiles, playerProfiles.specialtyBuyMode);
        await m.addColumn(playerProfiles, playerProfiles.autoUpgradeArtifacts);
        await _normalizeEquippedArtifacts();
      }
      if (from < 4) {
        await m.addColumn(playerProfiles, playerProfiles.characterLevel);
        await m.addColumn(playerProfiles, playerProfiles.characterExpMantissa);
        await m.addColumn(playerProfiles, playerProfiles.characterExpExponent);
        await _backfillCharacterLevel();
      }
      if (from < 5) {
        await m.addColumn(playerProfiles, playerProfiles.oracleInk);
        await m.addColumn(playerProfiles, playerProfiles.relicShards);
        await m.addColumn(
          playerProfiles,
          playerProfiles.claimedPullMilestonesMask,
        );
        await m.addColumn(pathMasteries, pathMasteries.isUnlocked);
        await m.addColumn(pathMasteries, pathMasteries.constellationLevel);
        await m.createTable(gachaBannerStates);
      }
      if (from < 6) {
        await m.createTable(grandTrials);
        await m.createTable(scribeProfiles);
        await m.createTable(scribeMilestoneTitles);
      }
      if (from < 6) {
        await seedInitialData();
      }
    },
  );

  /// Backfills Global Character Level from legacy Path levels (`1 + sum(level - 1)`)
  /// so upgrading from v1/v2/v3 preserves earned level-up base stats.
  Future<void> _backfillCharacterLevel() async {
    // Raw SQL avoids referencing columns added in later migrations (e.g. v5)
    // when upgrading directly from v1..v3 to v5+.
    final rows = await customSelect('SELECT current_level FROM path_masteries')
        .get();
    final totalUps = rows.fold<int>(
      0,
      (sum, r) => sum + ((r.read<int>('current_level')) - 1),
    );
    final level = 1 + (totalUps > 0 ? totalUps : 0);
    await (update(playerProfiles)..where((t) => t.id.equals(1))).write(
      PlayerProfilesCompanion(characterLevel: Value(level)),
    );
  }

  /// Unequips any duplicate or mismatched `(setPathId, equippedSlotId)` rows
  /// into the bag so each class has at most one equipped artifact per slot.
  Future<void> _normalizeEquippedArtifacts() async {
    final equipped =
        await (select(artifactItems)
              ..where((t) => t.equippedSlotId.isNotNull())
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    final seen = <String>{};
    for (final row in equipped) {
      final slot = row.equippedSlotId!;
      final key = '${row.setPathId}:$slot';
      if (slot != row.slotId || !seen.add(key)) {
        await (update(artifactItems)..where((t) => t.id.equals(row.id))).write(
          const ArtifactItemsCompanion(equippedSlotId: Value(null)),
        );
      }
    }
  }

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
          PathMasteriesCompanion.insert(
            pathId: path.id,
            isUnlocked: Value(!path.isMythic),
          ),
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

      for (var i = 0; i < kDisciplineSocketCount; i++) {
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

      for (final banner in GachaBannerId.values) {
        await into(gachaBannerStates).insert(
          GachaBannerStatesCompanion.insert(bannerId: banner.id),
          mode: InsertMode.insertOrIgnore,
        );
      }

      for (final trial in GrandTrialId.values) {
        await into(grandTrials).insert(
          GrandTrialsCompanion.insert(
            trialId: trial.id,
            displayName: trial.displayName,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }

      await into(scribeProfiles).insert(
        const ScribeProfilesCompanion(id: Value(1)),
        mode: InsertMode.insertOrIgnore,
      );

      for (final spec in kScribeTitleCatalog) {
        await into(scribeMilestoneTitles).insert(
          ScribeMilestoneTitlesCompanion.insert(
            titleKey: spec.titleKey,
            displayTitle: spec.displayTitle,
            isUnlocked: Value(spec.unlockedByDefault),
          ),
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

  Future<List<GachaBannerRecord>> getAllGachaBanners() {
    return (select(
      gachaBannerStates,
    )..orderBy([(t) => OrderingTerm.asc(t.bannerId)])).get();
  }

  Future<List<GrandTrialRow>> getAllGrandTrials() {
    return (select(
      grandTrials,
    )..orderBy([(t) => OrderingTerm.asc(t.trialId)])).get();
  }

  Future<ScribeProfileRow> getScribeProfile() async {
    final existing = await (select(
      scribeProfiles,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (existing != null) return existing;
    await into(scribeProfiles).insert(
      const ScribeProfilesCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(scribeProfiles)..where((t) => t.id.equals(1))).getSingle();
  }

  Future<List<ScribeMilestoneTitleRow>> getAllScribeTitles() {
    return (select(
      scribeMilestoneTitles,
    )..orderBy([(t) => OrderingTerm.asc(t.titleKey)])).get();
  }
}
