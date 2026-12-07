import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase (Drift SQLite v3)', () {
    test('creates schema v3 and seeds profile, paths, mats, sockets, strokes, base stats, and shrines', () async {
      final profile = await db.getProfile();
      final paths = await db.getAllPaths();
      final materials = await db.getAllMaterials();
      final sockets = await db.getAllSockets();
      final strokes = await db.getAllStrokes();
      final baseStats = await db.getAllBaseStats();
      final shrines = await db.getAllShrines();
      final artifacts = await db.getAllArtifactRows();

      expect(profile.id, 1);
      expect(profile.currentFloor, 1);
      expect(profile.highestFloor, 1);
      expect(profile.floorKills, 0);
      expect(profile.autoAdvance, isTrue);
      expect(profile.activePathId, PathId.warrior.id);
      expect(profile.themeMode, 'light');
      expect(profile.goldMantissa, 0.0);
      expect(profile.inkDustMantissa, 0.0);
      expect(profile.bossSeals, 0);
      expect(profile.reforgeStones, 0);
      expect(profile.autoSalvageRarity, -1);
      expect(profile.tutorialCompleted, isFalse);
      expect(profile.specialtyBuyMode, 'x1');
      expect(profile.autoUpgradeArtifacts, isFalse);

      expect(paths.length, PathId.values.length);
      expect(paths.every((p) => p.currentLevel == 1 && !p.isMastered), isTrue);

      expect(materials.length, PathId.values.length);
      expect(
        materials.every(
          (m) => m.amountMantissa == 0.0 && m.amountExponent == 0,
        ),
        isTrue,
      );

      expect(sockets.length, PathId.values.length);
      expect(
        sockets.map((s) => s.socketIndex).toList(),
        List<int>.generate(PathId.values.length, (i) => i),
      );
      expect(sockets.every((s) => s.equippedPathUltimate == null), isTrue);

      expect(strokes.length, PathId.values.length);
      expect(strokes.every((s) => s.isVisible), isTrue);

      expect(baseStats.length, BaseStatType.values.length);
      expect(baseStats.every((b) => b.level == 0), isTrue);

      expect(shrines.length, ShrineType.values.length);
      expect(shrines.every((s) => s.level == 0), isTrue);

      expect(artifacts, isEmpty);
    });

    test(
      'seedInitialData is idempotent and preserves existing mutations',
      () async {
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            currentFloor: Value(42),
            highestFloor: Value(42),
          ),
        );

        await db.seedInitialData();

        final profile = await db.getProfile();
        expect(profile.currentFloor, 42);
        expect((await db.getAllPaths()).length, PathId.values.length);
      },
    );

    test('migrates v1 SQLite database to v2 non-destructively', () async {
      final raw = sql.sqlite3.openInMemory();
      raw.execute('''
        CREATE TABLE player_profiles (
          id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
          current_floor INTEGER NOT NULL DEFAULT 1,
          highest_floor INTEGER NOT NULL DEFAULT 1,
          floor_kills INTEGER NOT NULL DEFAULT 0,
          auto_advance INTEGER NOT NULL DEFAULT 1,
          active_path_id TEXT NOT NULL DEFAULT 'warrior',
          last_epoch_ms INTEGER NOT NULL,
          dps_cached_mantissa REAL NOT NULL DEFAULT 0.0,
          dps_cached_exponent INTEGER NOT NULL DEFAULT 0,
          exp_per_sec_mantissa REAL NOT NULL DEFAULT 0.0,
          exp_per_sec_exponent INTEGER NOT NULL DEFAULT 0,
          avg_kill_seconds REAL NOT NULL DEFAULT 2.0,
          reduce_flash INTEGER NOT NULL DEFAULT 0,
          haptics_enabled INTEGER NOT NULL DEFAULT 1,
          theme_mode TEXT NOT NULL DEFAULT 'light'
        );
        CREATE TABLE path_masteries (
          path_id TEXT NOT NULL PRIMARY KEY,
          current_level INTEGER NOT NULL DEFAULT 1,
          exp_mantissa REAL NOT NULL DEFAULT 0.0,
          exp_exponent INTEGER NOT NULL DEFAULT 0,
          stat_level INTEGER NOT NULL DEFAULT 0,
          is_mastered INTEGER NOT NULL DEFAULT 0,
          mastered_at_epoch_ms INTEGER
        );
        CREATE TABLE inventory_materials (
          material_id TEXT NOT NULL PRIMARY KEY,
          amount_mantissa REAL NOT NULL DEFAULT 0.0,
          amount_exponent INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE discipline_sockets (
          socket_index INTEGER NOT NULL PRIMARY KEY,
          equipped_path_ultimate TEXT
        );
        CREATE TABLE equipped_strokes (
          stroke_id TEXT NOT NULL PRIMARY KEY,
          source_path_id TEXT NOT NULL,
          draw_order INTEGER NOT NULL,
          is_visible INTEGER NOT NULL DEFAULT 1
        );
        INSERT INTO player_profiles (id, current_floor, highest_floor, active_path_id, last_epoch_ms)
        VALUES (1, 77, 80, 'mage', 1764681600000);
        INSERT INTO path_masteries (path_id, current_level, stat_level, is_mastered)
        VALUES ('mage', 42, 12, 0);
        PRAGMA user_version = 1;
      ''');

      final migrated = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(migrated.close);

      final profile = await migrated.getProfile();
      expect(profile.currentFloor, 77);
      expect(profile.highestFloor, 80);
      expect(profile.activePathId, 'mage');
      expect(profile.goldMantissa, 0.0);
      expect(profile.bossSeals, 0);
      expect(profile.tutorialCompleted, isFalse);
      expect(profile.specialtyBuyMode, 'x1');
      expect(profile.autoUpgradeArtifacts, isFalse);

      final paths = await migrated.getAllPaths();
      expect(paths.length, PathId.values.length);
      final mage = paths.firstWhere((p) => p.pathId == 'mage');
      expect(mage.currentLevel, 42);
      expect(mage.statLevel, 12);

      expect((await migrated.getAllBaseStats()).length, 5);
      expect((await migrated.getAllShrines()).length, ShrineType.values.length);
      expect(await migrated.getAllArtifactRows(), isEmpty);
    });

    test('migrates v2 SQLite database to v3 non-destructively and normalizes duplicate equipped slots', () async {
      final raw = sql.sqlite3.openInMemory();
      raw.execute('''
          CREATE TABLE player_profiles (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            current_floor INTEGER NOT NULL DEFAULT 1,
            highest_floor INTEGER NOT NULL DEFAULT 1,
            floor_kills INTEGER NOT NULL DEFAULT 0,
            auto_advance INTEGER NOT NULL DEFAULT 1,
            active_path_id TEXT NOT NULL DEFAULT 'warrior',
            last_epoch_ms INTEGER NOT NULL,
            dps_cached_mantissa REAL NOT NULL DEFAULT 0.0,
            dps_cached_exponent INTEGER NOT NULL DEFAULT 0,
            exp_per_sec_mantissa REAL NOT NULL DEFAULT 0.0,
            exp_per_sec_exponent INTEGER NOT NULL DEFAULT 0,
            avg_kill_seconds REAL NOT NULL DEFAULT 2.0,
            reduce_flash INTEGER NOT NULL DEFAULT 0,
            haptics_enabled INTEGER NOT NULL DEFAULT 1,
            theme_mode TEXT NOT NULL DEFAULT 'light',
            gold_mantissa REAL NOT NULL DEFAULT 0.0,
            gold_exponent INTEGER NOT NULL DEFAULT 0,
            ink_dust_mantissa REAL NOT NULL DEFAULT 0.0,
            ink_dust_exponent INTEGER NOT NULL DEFAULT 0,
            boss_seals INTEGER NOT NULL DEFAULT 0,
            reforge_stones INTEGER NOT NULL DEFAULT 0,
            auto_salvage_rarity INTEGER NOT NULL DEFAULT -1,
            tutorial_completed INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE path_masteries (
            path_id TEXT NOT NULL PRIMARY KEY,
            current_level INTEGER NOT NULL DEFAULT 1,
            exp_mantissa REAL NOT NULL DEFAULT 0.0,
            exp_exponent INTEGER NOT NULL DEFAULT 0,
            stat_level INTEGER NOT NULL DEFAULT 0,
            is_mastered INTEGER NOT NULL DEFAULT 0,
            mastered_at_epoch_ms INTEGER
          );
          CREATE TABLE inventory_materials (
            material_id TEXT NOT NULL PRIMARY KEY,
            amount_mantissa REAL NOT NULL DEFAULT 0.0,
            amount_exponent INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE discipline_sockets (
            socket_index INTEGER NOT NULL PRIMARY KEY,
            equipped_path_ultimate TEXT
          );
          CREATE TABLE equipped_strokes (
            stroke_id TEXT NOT NULL PRIMARY KEY,
            source_path_id TEXT NOT NULL,
            draw_order INTEGER NOT NULL,
            is_visible INTEGER NOT NULL DEFAULT 1
          );
          CREATE TABLE artifact_items (
            id TEXT NOT NULL PRIMARY KEY,
            set_path_id TEXT NOT NULL,
            slot_id TEXT NOT NULL,
            rarity_id TEXT NOT NULL,
            item_floor INTEGER NOT NULL,
            enhance_level INTEGER NOT NULL DEFAULT 0,
            is_locked INTEGER NOT NULL DEFAULT 0,
            equipped_slot_id TEXT,
            main_stat_type TEXT NOT NULL,
            main_stat_value REAL NOT NULL,
            substats_json TEXT NOT NULL,
            unique_effect_id TEXT
          );
          CREATE TABLE base_stat_upgrades (
            stat_id TEXT NOT NULL PRIMARY KEY,
            level INTEGER NOT NULL DEFAULT 0
          );
          CREATE TABLE boss_shrine_upgrades (
            shrine_id TEXT NOT NULL PRIMARY KEY,
            level INTEGER NOT NULL DEFAULT 0
          );
          INSERT INTO player_profiles (
            id, current_floor, highest_floor, active_path_id, last_epoch_ms,
            gold_mantissa, gold_exponent, boss_seals, tutorial_completed
          ) VALUES (1, 95, 110, 'rogue', 1764681600000, 3.5, 5, 9, 1);
          INSERT INTO artifact_items (
            id, set_path_id, slot_id, rarity_id, item_floor, enhance_level,
            is_locked, equipped_slot_id, main_stat_type, main_stat_value, substats_json
          ) VALUES
            ('art_w1', 'warrior', 'weapon', 'red', 20, 2, 0, 'weapon', 'flat_strike', 50.0, '[]'),
            ('art_w2', 'warrior', 'weapon', 'blue', 25, 3, 1, 'weapon', 'flat_strike', 65.0, '[]'),
            ('art_m1', 'mage', 'weapon', 'green', 30, 1, 0, 'weapon', 'flat_strike', 70.0, '[]');
          PRAGMA user_version = 2;
        ''');

      final migrated = AppDatabase(NativeDatabase.opened(raw));
      addTearDown(migrated.close);

      final profile = await migrated.getProfile();
      expect(profile.currentFloor, 95);
      expect(profile.highestFloor, 110);
      expect(profile.activePathId, 'rogue');
      expect(profile.goldMantissa, 3.5);
      expect(profile.goldExponent, 5);
      expect(profile.bossSeals, 9);
      expect(profile.tutorialCompleted, isTrue);
      expect(profile.specialtyBuyMode, 'x1');
      expect(profile.autoUpgradeArtifacts, isFalse);

      final artifacts = await migrated.getAllArtifactRows();
      expect(artifacts, hasLength(3));
      final w1 = artifacts.firstWhere((a) => a.id == 'art_w1');
      final w2 = artifacts.firstWhere((a) => a.id == 'art_w2');
      final m1 = artifacts.firstWhere((a) => a.id == 'art_m1');
      expect(w1.equippedSlotId, 'weapon');
      expect(w2.equippedSlotId, isNull);
      expect(m1.equippedSlotId, 'weapon');
    });

    test('persists specialtyBuyMode and autoUpgradeArtifacts across GameController flush and reload', () async {
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          autoStartSimulationProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(gameControllerProvider.notifier);
      await controller.initialize(nowEpochMs: 1764681600000);

      controller.setSpecialtyBuyMode(StatBuyMode.max);
      controller.setAutoUpgradeArtifacts(true);
      await controller.flushToDatabase();

      final profile = await db.getProfile();
      expect(profile.specialtyBuyMode, 'max');
      expect(profile.autoUpgradeArtifacts, isTrue);

      final reloadedContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          autoStartSimulationProvider.overrideWithValue(false),
        ],
      );
      addTearDown(reloadedContainer.dispose);

      final reloadedController = reloadedContainer.read(
        gameControllerProvider.notifier,
      );
      await reloadedController.reloadFromDatabase();
      final reloadedCombat = reloadedContainer
          .read(gameControllerProvider)
          .combat;
      expect(reloadedCombat.specialtyBuyMode, StatBuyMode.max);
      expect(reloadedCombat.autoUpgradeArtifacts, isTrue);
    });
  });
}
