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
        PlayerProfilesCompanion(themeMode: Value(themeMode)),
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
      'renders main screen and sheets with zero overflow at 2.0x text scale on 360x640',
      (WidgetTester tester) async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);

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
              ],
              child: const AspilosApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Open Paths sheet at 2.0x scale
        final pathsBtn = find.text('PATHS');
        await tester.ensureVisible(pathsBtn);
        await tester.tap(pathsBtn);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();

        // Open Settings sheet at 2.0x scale
        final settingsBtn = find.text('SETTINGS');
        await tester.ensureVisible(settingsBtn);
        await tester.tap(settingsBtn);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
