import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/main.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> verifyGuidelines(
    WidgetTester tester, {
    required String themeMode,
  }) async {
    final handle = tester.ensureSemantics();
    try {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      await db.seedInitialData();
      await (db.update(db.playerProfiles)..where((t) => t.id.equals(1))).write(
        PlayerProfilesCompanion(
          themeMode: Value(themeMode),
          tutorialCompleted: const Value(true),
        ),
      );

      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  }

  group('Accessibility guidelines (WCAG 2.1 AA)', () {
    testWidgets(
      'meets tap target, label, and contrast guidelines (Light theme)',
      (WidgetTester tester) async {
        await verifyGuidelines(tester, themeMode: 'light');
      },
    );

    testWidgets(
      'meets tap target, label, and contrast guidelines (Dark theme)',
      (WidgetTester tester) async {
        await verifyGuidelines(tester, themeMode: 'dark');
      },
    );

    testWidgets(
      'renders all 6 windows and Settings with zero overflow at 2.0x text scale on 360x640',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData();
        await (db.update(
          db.playerProfiles,
        )..where((t) => t.id.equals(1))).write(
          const PlayerProfilesCompanion(tutorialCompleted: Value(true)),
        );

        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 640),
              textScaler: TextScaler.linear(2.0),
            ),
            child: ProviderScope(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                autoStartSimulationProvider.overrideWithValue(false),
                skipLoadingScreenProvider.overrideWithValue(true),
              ],
              child: const AspilosApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        for (final tab in const ['GEAR', 'PATHS', 'SUMMON', 'UPGRADES']) {
          final tabFinder = find.text(tab);
          await tester.tap(tabFinder);
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow on tab $tab',
          );
        }

        for (final moreTab in const ['SOCKETS', 'WARDROBE', 'STATS']) {
          await tester.tap(find.text('MORE'));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow opening MORE sheet for $moreTab',
          );
          await tester.tap(find.text(moreTab));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow on tab $moreTab',
          );
        }

        // Open Settings sheet at 2.0x scale
        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
