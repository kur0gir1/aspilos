import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase (Drift SQLite)', () {
    test('creates schema and seeds default profile, 6 paths, 6 mats, 5 sockets, 6 strokes', () async {
      final profile = await db.getProfile();
      final paths = await db.getAllPaths();
      final materials = await db.getAllMaterials();
      final sockets = await db.getAllSockets();
      final strokes = await db.getAllStrokes();

      expect(profile.id, 1);
      expect(profile.currentFloor, 1);
      expect(profile.highestFloor, 1);
      expect(profile.floorKills, 0);
      expect(profile.autoAdvance, isTrue);
      expect(profile.activePathId, PathId.warrior.id);
      expect(profile.themeMode, 'light');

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
  });
}
