import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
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

  group('AppDatabase (Drift SQLite v2)', () {
    test('creates schema v2 and seeds profile, paths, mats, sockets, strokes, base stats, and shrines', () async {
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

      expect(paths.length, 6);
      expect(paths.every((p) => p.currentLevel == 1 && !p.isMastered), isTrue);

      expect(materials.length, 6);
      expect(
        materials.every(
          (m) => m.amountMantissa == 0.0 && m.amountExponent == 0,
        ),
        isTrue,
      );

      expect(sockets.length, 5);
      expect(sockets.map((s) => s.socketIndex).toList(), [0, 1, 2, 3, 4]);
      expect(sockets.every((s) => s.equippedPathUltimate == null), isTrue);

      expect(strokes.length, 6);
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
        expect((await db.getAllPaths()).length, 6);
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

      final paths = await migrated.getAllPaths();
      expect(paths.length, 6);
      final mage = paths.firstWhere((p) => p.pathId == 'mage');
      expect(mage.currentLevel, 42);
      expect(mage.statLevel, 12);

      expect((await migrated.getAllBaseStats()).length, 5);
      expect((await migrated.getAllShrines()).length, 5);
      expect(await migrated.getAllArtifactRows(), isEmpty);
    });
  });
}
