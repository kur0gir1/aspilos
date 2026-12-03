import 'dart:math' as math;

import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/theme/aspilos_theme.dart';
import 'package:aspilos/ui/canvas/combat_animation_state.dart';
import 'package:aspilos/ui/canvas/floating_damage.dart';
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

        const pathChanged = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
          activePath: PathId.scribe,
        );
        expect(base.shouldRepaint(pathChanged), isTrue);

        const deathChanged = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
          enemyDeathProgress: 0.4,
        );
        expect(base.shouldRepaint(deathChanged), isTrue);

        const shakeChanged = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
          hitShakeIntensity: 0.5,
        );
        expect(base.shouldRepaint(shakeChanged), isTrue);

        const damagesChanged = StickmanPainter(
          colors: AspilosColors.light,
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: <PathId>[PathId.warrior, PathId.mage],
          floatingDamages: <FloatingDamageNumber>[
            FloatingDamageNumber(id: 1, text: '42', ageSeconds: 0.1),
          ],
        );
        expect(base.shouldRepaint(damagesChanged), isTrue);

        final critFlashColorChanged = StickmanPainter(
          colors: AspilosColors.light.copyWith(
            enemyCritFlash: const Color(0xFFCC9900),
          ),
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: const <PathId>[PathId.warrior, PathId.mage],
        );
        expect(base.shouldRepaint(critFlashColorChanged), isTrue);

        final pathColorChanged = StickmanPainter(
          colors: AspilosColors.light.copyWith(
            pathColors: <PathId, Color>{
              ...AspilosColors.light.pathColors,
              PathId.warrior: const Color(0xFF990000),
            },
          ),
          activePathLevel: 10,
          isBossEncounter: false,
          enemyHpFraction: 0.75,
          attackPhase: 0.25,
          tickCount: 5,
          disableAnimations: false,
          critFlashActive: false,
          visibleMasteredStrokes: const <PathId>[PathId.warrior, PathId.mage],
        );
        expect(base.shouldRepaint(pathColorChanged), isTrue);
      },
    );

    test(
      'FloatingDamageNumber.opacity fades linearly over 0.70s and clamps',
      () {
        const fresh = FloatingDamageNumber(id: 1, text: '12', ageSeconds: 0.0);
        const mid = FloatingDamageNumber(id: 2, text: '12', ageSeconds: 0.35);
        const expired = FloatingDamageNumber(
          id: 3,
          text: '12',
          ageSeconds: 0.70,
        );
        const negative = FloatingDamageNumber(
          id: 4,
          text: '12',
          ageSeconds: -0.2,
        );
        const overtime = FloatingDamageNumber(
          id: 5,
          text: '12',
          ageSeconds: 1.5,
        );

        expect(fresh.opacity, closeTo(1.0, 1e-9));
        expect(mid.opacity, closeTo(0.5, 1e-9));
        expect(expired.opacity, closeTo(0.0, 1e-9));
        expect(negative.opacity, closeTo(1.0, 1e-9));
        expect(overtime.opacity, closeTo(0.0, 1e-9));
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

    testWidgets(
      'renders per-class attack VFX cleanly for all 6 PathId values',
      (WidgetTester tester) async {
        for (final pathId in PathId.values) {
          await pumpCanvas(
            tester,
            brightness: Brightness.light,
            painter: StickmanPainter(
              colors: AspilosColors.light,
              activePathLevel: 25,
              isBossEncounter: false,
              enemyHpFraction: 0.6,
              attackPhase: 0.75,
              tickCount: 18,
              disableAnimations: false,
              critFlashActive: false,
              visibleMasteredStrokes: <PathId>[pathId],
              activePath: pathId,
            ),
          );

          expect(find.byType(CustomPaint), findsWidgets);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets('renders enemy death red-flash and fade at 0.2, 0.6, and 1.0', (
      WidgetTester tester,
    ) async {
      for (final progress in <double>[0.2, 0.6, 1.0]) {
        for (final isBoss in <bool>[false, true]) {
          await pumpCanvas(
            tester,
            brightness: Brightness.dark,
            painter: StickmanPainter(
              colors: AspilosColors.dark,
              activePathLevel: 40,
              isBossEncounter: isBoss,
              enemyHpFraction: 0.0,
              attackPhase: 0.0,
              tickCount: 30,
              disableAnimations: false,
              critFlashActive: false,
              visibleMasteredStrokes: const <PathId>[PathId.warrior],
              enemyDeathProgress: progress,
            ),
          );

          expect(find.byType(CustomPaint), findsWidgets);
          expect(tester.takeException(), isNull);
        }
      }
    });

    testWidgets(
      'renders normal, crit, DoT, and execute floating damage numbers cleanly',
      (WidgetTester tester) async {
        const damages = <FloatingDamageNumber>[
          FloatingDamageNumber(
            id: 1,
            text: '128',
            ageSeconds: 0.12,
            horizontalJitter: -0.6,
          ),
          FloatingDamageNumber(
            id: 2,
            text: '412',
            isCrit: true,
            ageSeconds: 0.22,
            horizontalJitter: 0.4,
          ),
          FloatingDamageNumber(
            id: 3,
            text: '35',
            isDot: true,
            ageSeconds: 0.38,
            horizontalJitter: -0.2,
          ),
          FloatingDamageNumber(
            id: 4,
            text: '999',
            isExecute: true,
            ageSeconds: 0.18,
            horizontalJitter: 0.7,
          ),
          FloatingDamageNumber(
            id: 5,
            text: '0',
            ageSeconds: 0.70,
            horizontalJitter: 0.0,
          ),
        ];

        for (final brightness in Brightness.values) {
          final colors = brightness == Brightness.dark
              ? AspilosColors.dark
              : AspilosColors.light;
          await pumpCanvas(
            tester,
            brightness: brightness,
            painter: StickmanPainter(
              colors: colors,
              activePathLevel: 60,
              isBossEncounter: true,
              enemyHpFraction: 0.25,
              attackPhase: 0.55,
              tickCount: 22,
              disableAnimations: false,
              critFlashActive: false,
              visibleMasteredStrokes: PathId.values,
              activePath: PathId.mage,
              floatingDamages: damages,
              hitShakeIntensity: 0.65,
            ),
          );

          expect(find.byType(CustomPaint), findsWidgets);
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'disableAnimations: true suppresses jitter, shake, and damage rise cleanly',
      (WidgetTester tester) async {
        await pumpCanvas(
          tester,
          brightness: Brightness.light,
          painter: const StickmanPainter(
            colors: AspilosColors.light,
            activePathLevel: 50,
            isBossEncounter: false,
            enemyHpFraction: 0.4,
            attackPhase: 0.75,
            tickCount: 77,
            disableAnimations: true,
            critFlashActive: false,
            visibleMasteredStrokes: PathId.values,
            activePath: PathId.cook,
            enemyDeathProgress: 0.4,
            hitShakeIntensity: 1.0,
            floatingDamages: <FloatingDamageNumber>[
              FloatingDamageNumber(
                id: 10,
                text: '250',
                isCrit: true,
                ageSeconds: 0.25,
                horizontalJitter: 0.9,
              ),
              FloatingDamageNumber(
                id: 11,
                text: '800',
                isExecute: true,
                ageSeconds: 0.15,
                horizontalJitter: -0.9,
              ),
            ],
          ),
        );

        expect(find.byType(CustomPaint), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders all 6 PathIds with critFlashActive true/false in light & dark and disableAnimations true',
      (WidgetTester tester) async {
        for (final brightness in Brightness.values) {
          final colors = brightness == Brightness.dark
              ? AspilosColors.dark
              : AspilosColors.light;
          for (final pathId in PathId.values) {
            for (final critActive in const <bool>[false, true]) {
              for (final disableAnim in const <bool>[false, true]) {
                await pumpCanvas(
                  tester,
                  brightness: brightness,
                  painter: StickmanPainter(
                    colors: colors,
                    activePathLevel: 50,
                    isBossEncounter: critActive && pathId.index.isEven,
                    enemyHpFraction: 0.5,
                    attackPhase: 0.65,
                    tickCount: 33,
                    disableAnimations: disableAnim,
                    critFlashActive: critActive,
                    visibleMasteredStrokes: <PathId>[pathId],
                    activePath: pathId,
                  ),
                );
                expect(find.byType(CustomPaint), findsWidgets);
                expect(tester.takeException(), isNull);
              }
            }
          }
        }
      },
    );

    test('CombatAnimationState drives swing, hitstop, recoil, particles, and HP trail', () {
      final anim = CombatAnimationState(seed: 7);
      expect(anim.isAttacking, isFalse);

      // Normal strike starts swing, spawns particles, recoils enemy, holds HP trail.
      anim.triggerAttack(isCrit: false, currentEnemyHpFraction: 0.6);
      expect(anim.isAttacking, isTrue);
      expect(anim.attackProgress, 0.0);
      expect(anim.enemyRecoil, greaterThan(0.0));
      expect(anim.particles, isNotEmpty);
      expect(anim.trailingHpFraction, 1.0);

      // Step past strike peak and verify combo chains cleanly on next hit.
      for (var i = 0; i < 15; i++) {
        anim.step(0.016, targetEnemyHpFraction: 0.6);
      }
      final prevCombo = anim.comboStep;
      anim.triggerAttack(isCrit: true, currentEnemyHpFraction: 0.3);
      expect(anim.comboStep, isNot(prevCombo));
      expect(anim.isInHitstop, isTrue);

      // During hitstop, attackProgress freezes while particles still advance.
      final frozenProgress = anim.attackProgress;
      anim.step(0.016, targetEnemyHpFraction: 0.3);
      expect(anim.attackProgress, equals(frozenProgress));

      // Step to completion: swing settles, recoil decays, particles expire, HP trail catches up.
      for (var i = 0; i < 60; i++) {
        anim.step(0.016, targetEnemyHpFraction: 0.3);
      }
      expect(anim.isAttacking, isFalse);
      expect(anim.enemyRecoil, closeTo(0.0, 1e-3));
      expect(anim.particles, isEmpty);
      expect(anim.trailingHpFraction, closeTo(0.3, 1e-3));

      anim.dispose();
    });
  });
}
