import 'dart:convert';

import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/data/update_service.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/main.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/ui/widgets/brush_frame.dart';
import 'package:aspilos/ui/widgets/sheets.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('v2.0 Game HUD, Tutorial & Segregated Windows', () {
    testWidgets(
      'completes interactive 4-step tutorial and unlocks starter Red artifact',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              autoStartSimulationProvider.overrideWithValue(false),
              skipLoadingScreenProvider.overrideWithValue(true),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('STEP 1/4: FIRST BRUSH STROKE'), findsOneWidget);
        await tester.tap(find.text('NEXT: BASE STATS'));
        await tester.pumpAndSettle();

        expect(find.text('STEP 2/4: GOLD & CLASS SPECIALTY'), findsOneWidget);
        await tester.tap(find.text('NEXT: EQUIPMENT'));
        await tester.pumpAndSettle();

        expect(find.text('STEP 3/4: 5-PIECE CLASS ARTIFACTS'), findsOneWidget);
        await tester.tap(find.text('CLAIM & EQUIP BLADE'));
        await tester.pumpAndSettle();

        // Starter Red Weapon is now equipped in Gear window
        expect(find.textContaining('[R1 RED] +0'), findsOneWidget);

        expect(find.text('STEP 4/4: SEGREGATED WINDOWS'), findsOneWidget);
        await tester.tap(find.text('BEGIN JOURNEY'));
        await tester.pumpAndSettle();
        expect(find.textContaining('STEP 4/4'), findsNothing);
      },
    );

    testWidgets(
      'navigates all 6 segregated windows and performs upgrades & Path switch',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(
            tutorialCompleted: Value(true),
            goldMantissa: Value(5.0),
            goldExponent: Value(2), // 500 Gold
            bossSeals: Value(5),
          ),
        );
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
              skipLoadingScreenProvider.overrideWithValue(true),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Upgrades window: spend material + Gold
        final specBtn = find.textContaining('UPGRADE FLAT PHYSICAL STRIKE');
        expect(specBtn, findsOneWidget);
        await tester.tap(specBtn);
        await tester.pumpAndSettle();

        final goldBtn = find.text('10G').first;
        await tester.ensureVisible(goldBtn);
        await tester.tap(goldBtn);
        await tester.pumpAndSettle();

        // 2. Switch to Paths window and activate Mage
        final pathsTab = find.text('PATHS');
        await tester.ensureVisible(pathsTab);
        await tester.tap(pathsTab);
        await tester.pumpAndSettle();
        expect(find.textContaining('PATHS & MASTERY LEDGER'), findsOneWidget);

        await tester.tap(find.text('MAGE'));
        await tester.pumpAndSettle();
        expect(find.textContaining('MAGE Lv.1'), findsOneWidget);

        // 3. Open Player Stats window via More sheet and verify breakdown sections
        await tester.tap(find.text('MORE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('STATS'));
        await tester.pumpAndSettle();
        expect(find.text('COMBAT TOTALS'), findsOneWidget);
        expect(find.textContaining('GLOBAL CHARACTER LEVEL'), findsOneWidget);

        // 4. Toggle Auto -> Farming Floor
        await tester.tap(find.text('AUTO'));
        await tester.pumpAndSettle();
        expect(find.text('FARMING'), findsOneWidget);
        expect(find.text('[FARMING]'), findsOneWidget);
      },
    );

    testWidgets(
      'equips mastered Ultimate in Sockets window and opens Wardrobe & Settings',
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
            tutorialCompleted: Value(true),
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

        final mockClient = MockClient(
          (_) async => http.Response(
            jsonEncode(<String, Object?>{
              'tag_name': 'v2.0.0',
              'html_url':
                  'https://github.com/kur0gir1/aspilos/releases/tag/v2.0.0',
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
              skipLoadingScreenProvider.overrideWithValue(true),
              updateServiceProvider.overrideWithValue(updater),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Sockets window via More sheet
        await tester.tap(find.text('MORE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SOCKETS'));
        await tester.pumpAndSettle();

        await tester.tap(find.textContaining('SOCKET 1 [EMPTY'));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining("Executioner's Weight"));
        await tester.pumpAndSettle();
        expect(find.textContaining('EXECUTIONER'), findsOneWidget);

        // Wardrobe window via More sheet
        await tester.tap(find.text('MORE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('WARDROBE'));
        await tester.pumpAndSettle();
        expect(find.text('SIGNATURE BRUSH WARDROBE'), findsOneWidget);
        expect(find.text('LAYER ORDER: 1/16'), findsOneWidget);

        // Settings gear icon on top right -> Dark polarity & GitHub Releases check
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('DARK'));
        await tester.pumpAndSettle();
        final ctx = tester.element(find.text('DARK'));
        expect(
          Theme.of(ctx).extension<AspilosColors>()!.canvasBg,
          const Color(0xFF111111),
        );

        final checkBtn = find.text('CHECK FOR UPDATES');
        await tester.ensureVisible(checkBtn);
        await tester.tap(checkBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('[UPDATE AVAILABLE] v2.0.0'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'persists Specialty MAX buy mode across tab switches and displays Class Level Mat Bonus in Stats',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(tutorialCompleted: Value(true)),
        );
        await (db.update(db.pathMasteries)
              ..where((t) => t.pathId.equals('warrior')))
            .write(const PathMasteriesCompanion(currentLevel: Value(11)));

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              autoStartSimulationProvider.overrideWithValue(false),
              skipLoadingScreenProvider.overrideWithValue(true),
            ],
            child: const AspilosApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Select MAX in UpgradesWindow
        final maxButton = find.widgetWithText(BrushButton, 'MAX');
        expect(maxButton, findsOneWidget);
        await tester.tap(maxButton);
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(AspilosApp)),
        );
        expect(
          container.read(gameControllerProvider).combat.specialtyBuyMode,
          StatBuyMode.max,
        );

        // Switch to Paths window
        final pathsTab = find.text('PATHS');
        await tester.ensureVisible(pathsTab);
        await tester.tap(pathsTab);
        await tester.pumpAndSettle();
        expect(find.textContaining('PATHS & MASTERY LEDGER'), findsOneWidget);

        // Switch to Stats window via More sheet and verify Class Level Mat Bonus (Lv.11 -> 1.50x)
        await tester.tap(find.text('MORE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('STATS'));
        await tester.pumpAndSettle();
        expect(find.text('Class Level Mat Bonus (Lv.11)'), findsOneWidget);
        expect(find.text('1.50x'), findsWidgets);

        // Switch back to Upgrades window and verify MAX is still selected
        final upgradesTab = find.text('UPGRADES');
        await tester.ensureVisible(upgradesTab);
        await tester.tap(upgradesTab);
        await tester.pumpAndSettle();

        expect(
          container.read(gameControllerProvider).combat.specialtyBuyMode,
          StatBuyMode.max,
        );
        final maxBrushButton = tester.widget<BrushButton>(
          find.widgetWithText(BrushButton, 'MAX'),
        );
        expect(maxBrushButton.isPrimary, isTrue);

        final profile = await (db.select(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).getSingle();
        expect(profile.specialtyBuyMode, 'max');
      },
    );
  });
}
