import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/offline_projection.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OfflineProjectionService', () {
    const baseEpoch = 1764681600000;

    test('suppresses modal below 30s while preserving kills', () {
      final result = OfflineProjectionService.project(
        OfflineProjectionInput(
          lastEpochMs: baseEpoch,
          nowEpochMs: baseEpoch + 20 * 1000,
          currentFloor: 1,
          highestFloor: 1,
          floorKills: 0,
          autoAdvance: true,
          dpsCached: BigNum.fromInt(500),
          activePathLevel: 1,
          activePathExp: BigNum.zero,
          activePathMastered: false,
          equippedUltimates: const <PathId>{},
        ),
      );

      expect(result.clockRollbackDetected, isFalse);
      expect(result.shouldShowModal, isFalse);
      expect(result.elapsedSeconds, closeTo(20.0, 1e-9));
      expect(result.gainedMaterial > BigNum.zero, isTrue);
    });

    test(
      'advances across regular floors and bosses when DPS passes 30s check',
      () {
        // Floor 10 boss HP is ~6,600. 1e5 DPS easily clears F9 + F10 boss and stalls later.
        final result = OfflineProjectionService.project(
          OfflineProjectionInput(
            lastEpochMs: baseEpoch,
            nowEpochMs: baseEpoch + 120 * 1000,
            currentFloor: 9,
            highestFloor: 9,
            floorKills: 0,
            autoAdvance: true,
            dpsCached: BigNum.fromInt(100000),
            activePathLevel: 1,
            activePathExp: BigNum.zero,
            activePathMastered: false,
            equippedUltimates: const <PathId>{},
          ),
        );

        expect(result.shouldShowModal, isTrue);
        expect(result.bossesDefeated, greaterThanOrEqualTo(1));
        expect(result.newFloor, greaterThan(10));
        expect(result.newHighestFloor, greaterThanOrEqualTo(result.newFloor));
      },
    );

    test(
      'falls back to F - 1 and farms continuously when boss DPS check fails',
      () {
        // Floor 10 boss HP is ~65,924. With 1,000 DPS, tBoss ≈ 65.9s > 30s -> must fail & farm F9.
        final result = OfflineProjectionService.project(
          OfflineProjectionInput(
            lastEpochMs: baseEpoch,
            nowEpochMs: baseEpoch + 3600 * 1000, // 1 hour
            currentFloor: 10,
            highestFloor: 10,
            floorKills: 0,
            autoAdvance: true,
            dpsCached: BigNum.fromInt(1000),
            activePathLevel: 1,
            activePathExp: BigNum.zero,
            activePathMastered: false,
            equippedUltimates: const <PathId>{},
          ),
        );

        expect(result.hitBossWall, isTrue);
        expect(result.blockedBossFloor, 10);
        expect(result.bossesDefeated, 0);
        expect(result.newFloor, 9);
        expect(result.newAutoAdvance, isFalse);
        expect(result.gainedMaterial > BigNum.fromInt(50), isTrue);
        expect(result.gainedExp > BigNum.zero, isTrue);
      },
    );

    test('caps offline progression at 12 hours (43,200s)', () {
      final result = OfflineProjectionService.project(
        OfflineProjectionInput(
          lastEpochMs: baseEpoch,
          nowEpochMs: baseEpoch + 48 * 3600 * 1000,
          currentFloor: 5,
          highestFloor: 5,
          floorKills: 0,
          autoAdvance: false,
          dpsCached: BigNum.fromInt(1000),
          activePathLevel: 1,
          activePathExp: BigNum.zero,
          activePathMastered: false,
          equippedUltimates: const <PathId>{},
        ),
      );

      expect(result.wasCappedAtMax, isTrue);
      expect(
        result.elapsedSeconds,
        closeTo(kMaxOfflineSeconds.toDouble(), 1e-9),
      );
    });

    test('rejects negative delta time on clock rollback with zero rewards', () {
      final result = OfflineProjectionService.project(
        OfflineProjectionInput(
          lastEpochMs: baseEpoch,
          nowEpochMs: baseEpoch - 600 * 1000,
          currentFloor: 24,
          highestFloor: 30,
          floorKills: 4,
          autoAdvance: true,
          dpsCached: BigNum.fromInt(50000),
          activePathLevel: 15,
          activePathExp: BigNum.fromInt(123),
          activePathMastered: false,
          equippedUltimates: const <PathId>{},
        ),
      );

      expect(result.clockRollbackDetected, isTrue);
      expect(result.shouldShowModal, isTrue);
      expect(result.elapsedSeconds, 0.0);
      expect(result.gainedMaterial, BigNum.zero);
      expect(result.gainedExp, BigNum.zero);
      expect(result.newFloor, 24);
      expect(result.newHighestFloor, 30);
      expect(result.newFloorKills, 4);
      expect(result.newAutoAdvance, isTrue);
      expect(result.newPathLevel, 15);
      expect(result.newPathExp, BigNum.fromInt(123));
    });

    test(
      'caps Path level at 100 and flags newlyMastered on offline EXP gain',
      () {
        final result = OfflineProjectionService.project(
          OfflineProjectionInput(
            lastEpochMs: baseEpoch,
            nowEpochMs: baseEpoch + 3600 * 1000,
            currentFloor: 150,
            highestFloor: 150,
            floorKills: 0,
            autoAdvance: false,
            dpsCached: BigNum.powBase(10.0, 20),
            activePathLevel: 95,
            activePathExp: BigNum.zero,
            activePathMastered: false,
            equippedUltimates: const <PathId>{},
          ),
        );

        expect(result.newPathLevel, kMaxPathLevel);
        expect(result.newPathExp, BigNum.zero);
        expect(result.newlyMastered, isTrue);
      },
    );

    test('scales offline material drops with ClassLevelMatMult from PlayerStatSummary', () {
      final multLv1 = PlayerStatSummary.compute(activePathLevel: 1)
          .materialMultiplier;
      final multLv100 = PlayerStatSummary.compute(activePathLevel: 100)
          .materialMultiplier;

      final resLv1 = OfflineProjectionService.project(
        OfflineProjectionInput(
          lastEpochMs: baseEpoch,
          nowEpochMs: baseEpoch + 3600 * 1000,
          currentFloor: 30,
          highestFloor: 30,
          floorKills: 0,
          autoAdvance: false,
          dpsCached: BigNum.fromInt(100000),
          activePathLevel: 1,
          activePathExp: BigNum.zero,
          activePathMastered: false,
          equippedUltimates: const <PathId>{},
          materialMultiplier: multLv1,
        ),
      );
      final resLv100 = OfflineProjectionService.project(
        OfflineProjectionInput(
          lastEpochMs: baseEpoch,
          nowEpochMs: baseEpoch + 3600 * 1000,
          currentFloor: 30,
          highestFloor: 30,
          floorKills: 0,
          autoAdvance: false,
          dpsCached: BigNum.fromInt(100000),
          activePathLevel: 100,
          activePathExp: BigNum.zero,
          activePathMastered: true,
          equippedUltimates: const <PathId>{},
          materialMultiplier: multLv100,
        ),
      );

      expect(
        resLv100.gainedMaterial.toDouble() / resLv1.gainedMaterial.toDouble(),
        closeTo(5.95, 0.02),
      );
    });
  });
}
