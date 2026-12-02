import 'package:aspilos/ui/canvas/crit_flash_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CritFlashController', () {
    test('allows first flash immediately and exposes 500 ms cooldown', () {
      expect(CritFlashController.minCooldownMs, 500);
      final controller = CritFlashController();

      expect(
        controller.tryTrigger(
          nowEpochMs: 1000,
          reduceFlash: false,
          disableAnimations: false,
        ),
        isTrue,
      );
    });

    test(
      'blocks bursts shorter than 500 ms and permits again at >= 500 ms',
      () {
        final controller = CritFlashController();

        expect(
          controller.tryTrigger(
            nowEpochMs: 1000,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isTrue,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 1050,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isFalse,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 1499,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isFalse,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 1500,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isTrue,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 1999,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isFalse,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 2100,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isTrue,
        );
      },
    );

    test('caps rapid Rogue + Cook 20 Hz hit bursts to <= 2 Hz', () {
      final controller = CritFlashController();
      final permittedTimestamps = <int>[];

      // Simulate 20 Hz critical strikes over a 2-second burst (40 hits).
      for (var tick = 0; tick < 40; tick++) {
        final nowMs = 10000 + tick * 50;
        if (controller.tryTrigger(
          nowEpochMs: nowMs,
          reduceFlash: false,
          disableAnimations: false,
        )) {
          permittedTimestamps.add(nowMs);
        }
      }

      expect(permittedTimestamps, <int>[10000, 10500, 11000, 11500]);
      for (var i = 1; i < permittedTimestamps.length; i++) {
        expect(
          permittedTimestamps[i] - permittedTimestamps[i - 1],
          greaterThanOrEqualTo(CritFlashController.minCooldownMs),
        );
      }

      // Every sliding 1000 ms window must emit <= 2 flashes (WCAG 2.3.1 < 3 Hz).
      for (final start in permittedTimestamps) {
        final withinSecond = permittedTimestamps
            .where((t) => t >= start && t < start + 1000)
            .length;
        expect(withinSecond, lessThanOrEqualTo(2));
      }
    });

    test(
      'always returns false when reduceFlash or disableAnimations is true',
      () {
        final controller = CritFlashController();

        expect(
          controller.tryTrigger(
            nowEpochMs: 1000,
            reduceFlash: true,
            disableAnimations: false,
          ),
          isFalse,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 1600,
            reduceFlash: false,
            disableAnimations: true,
          ),
          isFalse,
        );
        expect(
          controller.tryTrigger(
            nowEpochMs: 2200,
            reduceFlash: true,
            disableAnimations: true,
          ),
          isFalse,
        );

        // Suppressed calls must not consume the initial cooldown slot.
        expect(
          controller.tryTrigger(
            nowEpochMs: 2250,
            reduceFlash: false,
            disableAnimations: false,
          ),
          isTrue,
        );
      },
    );

    test('reset clears cooldown so the next eligible flash succeeds', () {
      final controller = CritFlashController();

      expect(
        controller.tryTrigger(
          nowEpochMs: 5000,
          reduceFlash: false,
          disableAnimations: false,
        ),
        isTrue,
      );
      expect(
        controller.tryTrigger(
          nowEpochMs: 5100,
          reduceFlash: false,
          disableAnimations: false,
        ),
        isFalse,
      );

      controller.reset();

      expect(
        controller.tryTrigger(
          nowEpochMs: 5100,
          reduceFlash: false,
          disableAnimations: false,
        ),
        isTrue,
      );
    });
  });
}
