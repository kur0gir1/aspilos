import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/main.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'shows sumi-e loading screen then transitions into ÁSPILOS v2 game HUD',
    (WidgetTester tester) async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            autoStartSimulationProvider.overrideWithValue(false),
          ],
          child: const AspilosApp(),
        ),
      );

      // Initial frame shows Loading Screen
      expect(find.text('PREPARING PARCHMENT & INK...'), findsOneWidget);

      // Hydration completes -> transitions into AspilosHomeScreen
      await tester.pumpAndSettle();

      expect(find.text('PREPARING PARCHMENT & INK...'), findsNothing);
      expect(find.text('F1 • 0/10 • CHAR Lv.1 • WARRIOR Lv.1'), findsOneWidget);
      expect(find.text('UPGRADES'), findsOneWidget);
      expect(find.text('GEAR'), findsOneWidget);
      expect(find.text('PATHS'), findsOneWidget);
      expect(find.text('SOCKETS'), findsOneWidget);
      expect(find.text('TRIALS'), findsOneWidget);
      expect(find.text('SUMMON'), findsOneWidget);

      final context = tester.element(find.text('UPGRADES'));
      final colors = Theme.of(context).extension<AspilosColors>();
      expect(colors, isNotNull);
      expect(colors!.canvasBg, const Color(0xFFF5F4F0));
      expect(colors.inkPrimary, const Color(0xFF000000));
    },
  );
}
