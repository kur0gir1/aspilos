import 'dart:convert';

import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/data/update_service.dart';
import 'package:aspilos/main.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/ui/widgets/sheets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Docket UI & Sheets', () {
    testWidgets('upgrades stat when affordable and switches Paths freely', (
      WidgetTester tester,
    ) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await db.seedInitialData();
      await (db.update(
        db.inventoryMaterials,
      )..where((t) => t.materialId.equals('iron_shavings'))).write(
        const InventoryMaterialsCompanion(
          amountMantissa: Value(5.0),
          amountExponent: Value(1), // 50 Iron Shavings
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            autoStartSimulationProvider.overrideWithValue(false),
          ],
          child: const AspilosApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Upgrade button should be affordable for 1x (cost 5)
      final upgradeFinder = find.textContaining('UPGRADE FLAT PHYSICAL STRIKE');
      expect(upgradeFinder, findsOneWidget);
      await tester.tap(upgradeFinder);
      await tester.pumpAndSettle();

      // Switch to Mage via Path Mastery Ledger
      final pathsBtn = find.text('PATHS');
      await tester.ensureVisible(pathsBtn);
      await tester.tap(pathsBtn);
      await tester.pumpAndSettle();
      expect(find.textContaining('PATH MASTERY LEDGER'), findsOneWidget);

      await tester.tap(find.text('MAGE'));
      await tester.pumpAndSettle();
      expect(find.textContaining('MAGE'), findsWidgets);

      // Toggle Auto-Advance -> Farming Floor
      await tester.tap(find.text('AUTO-ADVANCE'));
      await tester.pumpAndSettle();
      expect(find.text('FARMING FLOOR'), findsOneWidget);
      expect(find.text('[FARMING]'), findsOneWidget);
    });

    testWidgets(
      'equips mastered Ultimate in unlocked socket and opens Wardrobe',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            currentFloor: Value(100),
            highestFloor: Value(100),
          ),
        );
        await (db.update(
          db.pathMasteries,
        )..where((t) => t.pathId.equals('warrior'))).write(
          const PathMasteriesCompanion(
            currentLevel: Value(100),
            isMastered: Value(true),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              autoStartSimulationProvider.overrideWithValue(false),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Socket 1 is unlocked at Floor 100 and shows EMPTY
        final emptySocket = find.text('EMPTY');
        expect(emptySocket, findsOneWidget);
        await tester.ensureVisible(emptySocket);
        await tester.tap(emptySocket);
        await tester.pumpAndSettle();

        await tester.tap(find.textContaining("Executioner's Weight"));
        await tester.pumpAndSettle();
        expect(find.text('WAR'), findsOneWidget);

        // Open Wardrobe and confirm Warrior brush layer is unlocked
        final wardrobeBtn = find.text('WARDROBE');
        await tester.ensureVisible(wardrobeBtn);
        await tester.tap(wardrobeBtn);
        await tester.pumpAndSettle();
        expect(find.text('SIGNATURE BRUSH WARDROBE'), findsOneWidget);
        expect(find.text('LAYER ORDER: 1'), findsOneWidget);
      },
    );

    testWidgets(
      'Settings sheet switches Dark polarity and checks GitHub Releases',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final mockClient = MockClient(
          (_) async => http.Response(
            jsonEncode(<String, Object?>{
              'tag_name': 'v1.2.0',
              'html_url':
                  'https://github.com/kur0gir1/aspilos/releases/tag/v1.2.0',
              'assets': const <Object?>[],
            }),
            200,
          ),
        );
        final updater = UpdateService(
          client: mockClient,
          currentVersionReader: () async => '1.0.0',
        );
        addTearDown(updater.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              autoStartSimulationProvider.overrideWithValue(false),
              updateServiceProvider.overrideWithValue(updater),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        final settingsBtn = find.text('SETTINGS');
        await tester.ensureVisible(settingsBtn);
        await tester.tap(settingsBtn);
        await tester.pumpAndSettle();

        // Switch to Dark theme polarity
        await tester.tap(find.text('DARK'));
        await tester.pumpAndSettle();
        final ctx = tester.element(find.text('DARK'));
        expect(
          Theme.of(ctx).extension<AspilosColors>()!.canvasBg,
          const Color(0xFF111111),
        );

        // Check for GitHub Release updates
        final checkBtn = find.text('CHECK FOR UPDATES');
        await tester.ensureVisible(checkBtn);
        await tester.tap(checkBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('[UPDATE AVAILABLE] v1.2.0'),
          findsOneWidget,
        );
      },
    );
  });
}
