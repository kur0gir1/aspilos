import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/ui/widgets/living_scroll.dart';
import 'package:aspilos/ui/windows/grand_trials_window.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget harness(Widget child) => ProviderScope(
  child: MaterialApp(
    theme: ThemeData.light().copyWith(extensions: const [AspilosColors.light]),
    home: Scaffold(
      body: Center(child: SizedBox(width: 320, child: child)),
    ),
  ),
);

void main() {
  testWidgets(
    'Trials exposes daily objectives and training durations on narrow screens',
    (tester) async {
      await tester.pumpWidget(harness(const GrandTrialsWindow()));
      await tester.tap(find.text('TRAINING DUMMY'));
      await tester.pumpAndSettle();
      for (final t in [10, 30, 60]) {
        expect(find.text('${t}s'), findsOneWidget);
      }
      await tester.ensureVisible(find.textContaining('DAILY SCROLL'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('DAILY SCROLL'));
      await tester.pumpAndSettle();
      expect(find.text('Paths with a kill'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('Living Scroll reveals the fifth landscape at 401', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        SingleChildScrollView(
          child: LivingScroll(
            combat: CombatState.initial().copyWith(highestFloor: 401),
          ),
        ),
      ),
    );
    await tester.tap(find.textContaining('THE LIVING SCROLL'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Forgotten Shrine'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
