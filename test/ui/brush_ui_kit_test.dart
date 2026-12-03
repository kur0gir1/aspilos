import 'dart:ui' show Tristate;

import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/theme/aspilos_colors.dart';
import 'package:aspilos/theme/aspilos_theme.dart';
import 'package:aspilos/ui/widgets/brush_frame.dart';
import 'package:aspilos/ui/widgets/brush_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapTheme({
    required Brightness brightness,
    required Widget child,
    bool disableAnimations = false,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: const Size(412, 915),
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        theme: buildAspilosTheme(brightness: brightness),
        home: Scaffold(body: Center(child: child)),
      ),
    );
  }

  group('AspilosColors 10-tier rarity tokens', () {
    test('provides measured light and dark tokens with clamping', () {
      const light = AspilosColors.light;
      const dark = AspilosColors.dark;

      expect(light.rarityInk.length, 10);
      expect(dark.rarityInk.length, 10);
      expect(light.enemyDeathFlash, const Color(0xFFA61C1C));
      expect(dark.enemyDeathFlash, const Color(0xFFF26D6D));

      // Clamping bounds
      expect(light.rarityInkAt(-3), light.rarityInk[0]);
      expect(light.rarityInkAt(99), light.rarityInk[9]);
      expect(dark.rarityInkAt(-1), dark.rarityInk[0]);
      expect(dark.rarityInkAt(15), dark.rarityInk[9]);

      // Card backgrounds: White (7) -> #FFFFFF, Black (8) -> #000000, else canvasBg
      for (var i = 0; i < 10; i++) {
        if (i == 7) {
          expect(light.rarityCardBgAt(i), const Color(0xFFFFFFFF));
          expect(dark.rarityCardBgAt(i), const Color(0xFFFFFFFF));
        } else if (i == 8) {
          expect(light.rarityCardBgAt(i), const Color(0xFF000000));
          expect(dark.rarityCardBgAt(i), const Color(0xFF000000));
        } else {
          expect(light.rarityCardBgAt(i), light.canvasBg);
          expect(dark.rarityCardBgAt(i), dark.canvasBg);
        }
      }

      // Borders: White (7) -> inkPrimary, Black (8) -> #FFFFFF, Rainbow (9) -> rarityInkAt(9)
      expect(light.rarityBorderAt(7), light.inkPrimary);
      expect(dark.rarityBorderAt(7), dark.inkPrimary);
      expect(light.rarityBorderAt(8), const Color(0xFFFFFFFF));
      expect(dark.rarityBorderAt(8), const Color(0xFFFFFFFF));
      expect(light.rarityBorderAt(9), light.rarityInkAt(9));
      expect(dark.rarityBorderAt(9), dark.rarityInkAt(9));
      expect(light.rarityBorderAt(0), light.rarityInkAt(0));
      expect(dark.rarityBorderAt(4), dark.rarityInkAt(4));

      // Rainbow sweep colors cover ROYGBIV measured ink stops
      expect(light.rainbowSweepColors.length, 8);
      expect(
        light.rainbowSweepColors.take(7).toList(),
        light.rarityInk.take(7).toList(),
      );
      expect(light.rainbowSweepColors.last, light.rarityInk[0]);

      // copyWith and lerp preserve 10-tier rarity tokens
      final copied = light.copyWith(enemyDeathFlash: const Color(0xFF123456));
      expect(copied.enemyDeathFlash, const Color(0xFF123456));
      expect(copied.rarityInk, light.rarityInk);

      final lerped = light.lerp(dark, 0.5);
      expect(lerped.rarityInk.length, 10);
      expect(
        lerped.enemyDeathFlash,
        Color.lerp(light.enemyDeathFlash, dark.enemyDeathFlash, 0.5),
      );
    });

    test(
      'provides exact v2.5.0 class colors and enemyCritFlash for light & dark',
      () {
        const light = AspilosColors.light;
        const dark = AspilosColors.dark;

        // Exact PALETTE §1.5 Light class accents
        expect(light.pathColorFor(PathId.warrior), const Color(0xFFA81D1D));
        expect(light.pathColorFor(PathId.mage), const Color(0xFF5E2B97));
        expect(light.pathColorFor(PathId.rogue), const Color(0xFF186343));
        expect(light.pathColorFor(PathId.scribe), const Color(0xFF164E9E));
        expect(light.pathColorFor(PathId.cook), const Color(0xFF805300));
        expect(light.pathColorFor(PathId.blacksmith), const Color(0xFF9E4108));

        // Exact PALETTE §1.5 Dark class accents
        expect(dark.pathColorFor(PathId.warrior), const Color(0xFFF47171));
        expect(dark.pathColorFor(PathId.mage), const Color(0xFFC28BFF));
        expect(dark.pathColorFor(PathId.rogue), const Color(0xFF5CD69D));
        expect(dark.pathColorFor(PathId.scribe), const Color(0xFF6EA8FF));
        expect(dark.pathColorFor(PathId.cook), const Color(0xFFF0C04A));
        expect(dark.pathColorFor(PathId.blacksmith), const Color(0xFFF59A52));

        // Exact Gilded Crit Flash tokens
        expect(light.enemyCritFlash, const Color(0xFFB38200));
        expect(dark.enemyCritFlash, const Color(0xFFF5D042));

        // copyWith preserves and overrides enemyCritFlash & pathColors
        final customMap = <PathId, Color>{
          ...light.pathColors,
          PathId.warrior: const Color(0xFF112233),
        };
        final copied = light.copyWith(
          enemyCritFlash: const Color(0xFF445566),
          pathColors: customMap,
        );
        expect(copied.enemyCritFlash, const Color(0xFF445566));
        expect(copied.pathColorFor(PathId.warrior), const Color(0xFF112233));
        expect(
          copied.pathColorFor(PathId.mage),
          light.pathColorFor(PathId.mage),
        );

        // Fallback to inkPrimary if pathColors map omits a key
        final emptyPaths = light.copyWith(pathColors: const <PathId, Color>{});
        expect(emptyPaths.pathColorFor(PathId.rogue), light.inkPrimary);

        // lerp interpolates enemyCritFlash and all 6 pathColors
        final lerped = light.lerp(dark, 0.5);
        expect(
          lerped.enemyCritFlash,
          Color.lerp(light.enemyCritFlash, dark.enemyCritFlash, 0.5),
        );
        for (final path in PathId.values) {
          expect(
            lerped.pathColorFor(path),
            Color.lerp(light.pathColorFor(path), dark.pathColorFor(path), 0.5),
          );
        }
      },
    );
  });

  group('DryBrushFrame', () {
    testWidgets(
      'renders all 10 rarity tiers cleanly in Light and Dark themes',
      (WidgetTester tester) async {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          for (var tier = 0; tier < 10; tier++) {
            await tester.pumpWidget(
              wrapTheme(
                brightness: brightness,
                disableAnimations: true,
                child: DryBrushFrame(
                  rarityIndex: tier,
                  isSelected: tier == 3,
                  child: Text('TIER $tier'),
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            expect(find.text('TIER $tier'), findsOneWidget);
          }
        }
      },
    );

    testWidgets(
      'animates Rainbow (tier 9) smoothly when reduced motion is off',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          wrapTheme(
            brightness: Brightness.light,
            disableAnimations: false,
            child: const DryBrushFrame(rarityIndex: 9, child: Text('RAINBOW')),
          ),
        );
        await tester.pump(const Duration(milliseconds: 250));
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
        expect(find.text('RAINBOW'), findsOneWidget);
      },
    );
  });

  group('BrushButton', () {
    testWidgets(
      'triggers onPressed, enforces >= 48x48 touch target, and exposes Semantics',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        try {
          var taps = 0;

          await tester.pumpWidget(
            wrapTheme(
              brightness: Brightness.light,
              child: BrushButton(
                label: 'OK',
                semanticLabel: 'Confirm Action',
                icon: BrushIconType.sword,
                isPrimary: true,
                onPressed: () => taps++,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final buttonFinder = find.byType(BrushButton);
          final size = tester.getSize(buttonFinder);
          expect(size.width, greaterThanOrEqualTo(48.0));
          expect(size.height, greaterThanOrEqualTo(48.0));

          final semantics = tester.getSemantics(buttonFinder);
          expect(semantics.label, 'Confirm Action');
          expect(semantics.flagsCollection.isButton, isTrue);
          expect(semantics.flagsCollection.isEnabled, Tristate.isTrue);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await tester.tap(buttonFinder);
          await tester.pumpAndSettle();
          expect(taps, 1);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets('ignores taps when disabled and respects disableAnimations', (
      WidgetTester tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(
        wrapTheme(
          brightness: Brightness.dark,
          disableAnimations: true,
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrushButton(
                label: 'LOCKED',
                icon: BrushIconType.lock,
                isPrimary: false,
                onPressed: null,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(BrushButton));
      await tester.pumpAndSettle();
      expect(taps, 0);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  group('BrushIcon', () {
    testWidgets(
      'renders every BrushIconType value in Light and Dark themes without error',
      (WidgetTester tester) async {
        expect(BrushIconType.values.length, 28);

        for (final brightness in [Brightness.light, Brightness.dark]) {
          await tester.pumpWidget(
            wrapTheme(
              brightness: brightness,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final iconType in BrushIconType.values)
                    BrushIcon(type: iconType, size: 24),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            find.byType(BrushIcon),
            findsNWidgets(BrushIconType.values.length),
          );
        }
      },
    );
  });
}
