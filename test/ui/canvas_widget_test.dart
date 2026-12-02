import 'dart:math' as math;

import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/theme/aspilos_theme.dart';
import 'package:aspilos/ui/canvas/stickman_painter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('StickmanPainter static helpers', () {
    test('strokeWidthForLevel scales linearly from 1.5 dp (Lv. 1) to 4.0 dp (Lv. 100)', () {
      expect(StickmanPainter.strokeWidthForLevel(1), closeTo(1.5, 1e-9));
      expect(StickmanPainter.strokeWidthForLevel(100), closeTo(4.0, 1e-9));

      // Clamps out-of-range inputs cleanly.
      expect(StickmanPainter.strokeWidthForLevel(0), closeTo(1.5, 1e-9));
      expect(StickmanPainter.strokeWidthForLevel(150), closeTo(4.0, 1e-9));

      // Strictly monotonic across levels 1..100.
      var previous = StickmanPainter.strokeWidthForLevel(1);
      for (var level = 2; level <= 100; level++) {
        final current = StickmanPainter.strokeWidthForLevel(level);
        expect(current, greaterThan(previous));
        previous = current;
      }
    });

    test('applyJitter returns exact point at 0.0 intensity and bounds within ±1.2 dp', () {
      const origin = Offset(42.5, 88.25);

      expect(
        StickmanPainter.applyJitter(origin, 0.0, math.Random(7)),
        equals(origin),
      );

      final rng = math.Random(1337);
      var observedNonZero = false;
      for (var i = 0; i < 500; i++) {
        final jittered = StickmanPainter.applyJitter(origin, 1.2, rng);
        final dx = jittered.dx - origin.dx;
        final dy = jittered.dy - origin.dy;
        expect(dx, inInclusiveRange(-1.2, 1.2));
        expect(dy, inInclusiveRange(-1.2, 1.2));
        if (dx != 0.0 || dy != 0.0) {
          observedNonZero = true;
        }
      }
      expect(observedNonZero, isTrue);
    });

    test(
      'shouldRepaint compares scalar fields, colors, and ordered stroke lists',
      () {
        const base = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
        );

        final identicalCopy = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
        );
        expect(base.shouldRepaint(identicalCopy), isFalse);

        final reorderedStrokes = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.mage, PathId.warrior],
        );
        expect(base.shouldRepaint(reorderedStrokes), isTrue);

        const darkTheme = StickmanPainter(
          colors: AspilosColors.dark,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
        );
        expect(base.shouldRepaint(darkTheme), isTrue);

        const critChanged = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: true,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
        );
        expect(base.shouldRepaint(critChanged), isTrue);
      },
    );
  });

  group('StickmanPainter widget rendering', () {
    Future<void> pumpCanvas(
      WidgetTester tester, {
      required Brightness brightness,
      required StickmanPainter painter,
      Size size = const Size(360, 240),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAspilosTheme(brightness: brightness),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: CustomPaint(painter: painter),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('renders Light Parchment regular encounter with Lv. 1 stroke', (
      WidgetTester tester,
    ) async {
      await pumpCanvas(
        tester,
        brightness: Brightness.light,
        painter: const StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 1,
          isBossEncounter: false,
          enemyHpFraction: 0.8,
          attackPhase: 0.4,
          tickCount: 12,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[],
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Dark Sumi Boss encounter with crit flash active', (
      WidgetTester tester,
    ) async {
      await pumpCanvas(
        tester,
        brightness: Brightness.dark,
        painter: const StickmanPainter(
          colors: AspilosColors.dark,
          activePathLevel: 100,
          isBossEncounter: true,
          enemyHpFraction: 0.35,
          attackPhase: 0.5,
          tickCount: 44,
          disableAnimations: false,
          critFlashActive: true,
          visibleMasteredStrokes: PathId.values,
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders all 6 Signature Brush assets in Light theme with disableAnimations',
      (WidgetTester tester) async {
        await pumpCanvas(
          tester,
          brightness: Brightness.light,
          painter: StickmanPainter(
            colors: AspilosColors.light,
            activePathLevel: 100,
            isBossEncounter: true,
            enemyHpFraction: 1.0,
            attackPhase: 0.6,
            tickCount: 99,
            disableAnimations: true,
            critFlashActive: false,
            visibleMasteredStrokes: PathId.values.reversed.toList(),
          ),
        );

        expect(find.byType(CustomPaint), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('handles zero HP and degenerate Size.zero without throwing', (
      WidgetTester tester,
    ) async {
      await pumpCanvas(
        tester,
        brightness: Brightness.light,
        size: Size.zero,
        painter: const StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 50,
          isBossEncounter: false,
          enemyHpFraction: 0.0,
          attackPhase: 0.0,
          tickCount: 0,
          disableAnimations: false,
          critFlashActive: true,
          visibleMasteredStrokes: PathId.values,
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
