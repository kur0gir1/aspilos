import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/main.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'boots ÁSPILOS parchment home screen with measured theme tokens',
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
      await tester.pumpAndSettle();

      expect(find.text('F1  •  0/10'), findsOneWidget);
      expect(find.textContaining('WARRIOR'), findsOneWidget);
      final context = tester.element(find.text('PATHS'));
      final colors = Theme.of(context).extension<AspilosColors>();
      expect(colors, isNotNull);
      expect(colors!.canvasBg, const Color(0xFFF5F4F0));
      expect(colors.inkPrimary, const Color(0xFF000000));
    },
  );
}
