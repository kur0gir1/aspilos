import 'dart:math' as math;

import 'bignum.dart';
import 'formulas.dart';
import 'path_id.dart';

class OfflineProjectionInput {
  const OfflineProjectionInput({
    required this.lastEpochMs,
    required this.nowEpochMs,
    required this.currentFloor,
    required this.highestFloor,
    required this.floorKills,
    required this.autoAdvance,
    required this.dpsCached,
    required this.activePathLevel,
    required this.activePathExp,
    required this.activePathMastered,
    required this.equippedUltimates,
    this.armorShred = 0.0,
    this.materialMultiplier = 1.0,
    this.goldMultiplier = 1.0,
    this.bossTimerSeconds = kBossTimerSeconds,
    this.offlineCapSeconds = kMaxOfflineSeconds,
  });

  final int lastEpochMs;
  final int nowEpochMs;
  final int currentFloor;
  final int highestFloor;
  final int floorKills;
  final bool autoAdvance;
  final BigNum dpsCached;
  final int activePathLevel;
  final BigNum activePathExp;
  final bool activePathMastered;
  final Set<PathId> equippedUltimates;
  final double armorShred;
  final double materialMultiplier;
  final double goldMultiplier;
  final double bossTimerSeconds;
  final int offlineCapSeconds;
}

class OfflineProjectionResult {
  const OfflineProjectionResult({
    required this.clockRollbackDetected,
    required this.wasCappedAtMax,
    required this.shouldShowModal,
    required this.elapsedSeconds,
    required this.newFloor,
    required this.newHighestFloor,
    required this.newFloorKills,
    required this.newAutoAdvance,
    required this.bossesDefeated,
    required this.hitBossWall,
    required this.blockedBossFloor,
    required this.gainedMaterial,
    this.gainedGold = BigNum.zero,
    required this.gainedExp,
    required this.newPathLevel,
    required this.newPathExp,
    required this.newlyMastered,
  });

  final bool clockRollbackDetected;
  final bool wasCappedAtMax;
  final bool shouldShowModal;
  final double elapsedSeconds;
  final int newFloor;
  final int newHighestFloor;
  final int newFloorKills;
  final bool newAutoAdvance;
  final int bossesDefeated;
  final bool hitBossWall;
  final int? blockedBossFloor;
  final BigNum gainedMaterial;
  final BigNum gainedGold;
  final BigNum gainedExp;
  final int newPathLevel;
  final BigNum newPathExp;
  final bool newlyMastered;
}

/// Algebraic offline progression service (`specs.md §5.8`).
///
/// Advances through regular floors and 30s bosses while the DPS check passes,
/// then falls back to `F - 1` continuous farming on the first unbeatable boss.
class OfflineProjectionService {
  const OfflineProjectionService._();

  static const int _maxLoopIterations = 20000;

  static OfflineProjectionResult project(OfflineProjectionInput input) {
    final rawDeltaSec = (input.nowEpochMs - input.lastEpochMs) / 1000.0;

    if (rawDeltaSec < 0.0) {
      return OfflineProjectionResult(
        clockRollbackDetected: true,
        wasCappedAtMax: false,
        shouldShowModal: true,
        elapsedSeconds: 0.0,
        newFloor: input.currentFloor,
        newHighestFloor: input.highestFloor,
        newFloorKills: input.floorKills,
        newAutoAdvance: input.autoAdvance,
        bossesDefeated: 0,
        hitBossWall: false,
        blockedBossFloor: null,
        gainedMaterial: BigNum.zero,
        gainedGold: BigNum.zero,
        gainedExp: BigNum.zero,
        newPathLevel: input.activePathLevel,
        newPathExp: input.activePathExp,
        newlyMastered: false,
      );
    }

    final capSeconds = math.max(kMaxOfflineSeconds, input.offlineCapSeconds);
    final bossLimit = math.max(kBossTimerSeconds, input.bossTimerSeconds);
    final wasCappedAtMax = rawDeltaSec > capSeconds;
    final elapsed = math.min(rawDeltaSec, capSeconds.toDouble());
    var remSec = elapsed;

    var floor = math.max(1, input.currentFloor);
    var highestFloor = math.max(floor, input.highestFloor);
    var floorKills = input.floorKills.clamp(0, kKillsPerFloor - 1);
    var autoAdvance = input.autoAdvance;
    var bossesDefeated = 0;
    var hitBossWall = false;
    int? blockedBossFloor;
    var gainedMaterial = BigNum.zero;
    var gainedGold = BigNum.zero;
    var gainedExp = BigNum.zero;

    if (remSec > 0.0 && !input.dpsCached.isZero) {
      for (
        var i = 0;
        i < _maxLoopIterations && remSec > 0.0 && autoAdvance;
        i++
      ) {
        if (isBossFloor(floor)) {
          final tBoss = estimateBossKillSeconds(
            floor: floor,
            baseDps: input.dpsCached,
            equippedUltimates: input.equippedUltimates,
            armorShred: input.armorShred,
          );
          if (tBoss <= bossLimit) {
            if (remSec >= tBoss) {
              gainedMaterial += floorMaterialDrop(
                floor,
                isBoss: true,
                materialMultiplier: input.materialMultiplier,
                activePathLevel: input.activePathLevel,
              ).scale(kOfflineMaterialFactor);
              gainedGold += goldDrop(
                floor,
                isBoss: true,
                goldMultiplier: input.goldMultiplier,
              ).scale(kOfflineMaterialFactor);
              gainedExp += mobExpDrop(
                floor,
                isBoss: true,
              ).scale(kOfflineExpFactor);
              remSec -= tBoss;
              bossesDefeated++;
              floor++;
              floorKills = 0;
              highestFloor = math.max(highestFloor, floor);
            } else {
              remSec = 0.0;
            }
          } else {
            hitBossWall = true;
            blockedBossFloor = floor;
            floor = math.max(1, floor - 1);
            floorKills = 0;
            autoAdvance = false;
            break;
          }
        } else {
          final tKill = math.max(
            kMinKillSeconds,
            mobHealth(floor).ratioTo(input.dpsCached),
          );
          if (!tKill.isFinite) {
            remSec = 0.0;
            break;
          }
          final killsNeeded = (kKillsPerFloor - floorKills).clamp(
            1,
            kKillsPerFloor,
          );
          final tClear = killsNeeded * tKill;

          if (remSec >= tClear) {
            gainedMaterial += floorMaterialDrop(
              floor,
              materialMultiplier: input.materialMultiplier,
              activePathLevel: input.activePathLevel,
            ).scale(killsNeeded * kOfflineMaterialFactor);
            gainedGold += goldDrop(
              floor,
              goldMultiplier: input.goldMultiplier,
            ).scale(killsNeeded * kOfflineMaterialFactor);
            gainedExp += mobExpDrop(floor)
                .scale(killsNeeded * kOfflineExpFactor);
            remSec -= tClear;
            floor++;
            floorKills = 0;
            highestFloor = math.max(highestFloor, floor);
          } else {
            final killsDone = (remSec / tKill).floor();
            if (killsDone > 0) {
              gainedMaterial += floorMaterialDrop(
                floor,
                materialMultiplier: input.materialMultiplier,
                activePathLevel: input.activePathLevel,
              ).scale(killsDone * kOfflineMaterialFactor);
              gainedGold += goldDrop(
                floor,
                goldMultiplier: input.goldMultiplier,
              ).scale(killsDone * kOfflineMaterialFactor);
              gainedExp += mobExpDrop(floor)
                  .scale(killsDone * kOfflineExpFactor);
              floorKills = (floorKills + killsDone) % kKillsPerFloor;
            }
            remSec = 0.0;
          }
        }
      }

      if (remSec > 0.0 && !autoAdvance) {
        final farmFloor = isBossFloor(floor) ? math.max(1, floor - 1) : floor;
        final tKill = math.max(
          kMinKillSeconds,
          mobHealth(farmFloor).ratioTo(input.dpsCached),
        );
        if (tKill.isFinite) {
          final kills = remSec / tKill;
          gainedMaterial += floorMaterialDrop(
            farmFloor,
            materialMultiplier: input.materialMultiplier,
            activePathLevel: input.activePathLevel,
          ).scale(kills * kOfflineMaterialFactor);
          gainedGold += goldDrop(
            farmFloor,
            goldMultiplier: input.goldMultiplier,
          ).scale(kills * kOfflineMaterialFactor);
          gainedExp += mobExpDrop(farmFloor).scale(kills * kOfflineExpFactor);
        }
        remSec = 0.0;
      }
    }

    final finalMaterial = gainedMaterial.floor();
    final finalGold = gainedGold.floor();
    var level = input.activePathLevel.clamp(1, kMaxPathLevel);
    var exp = input.activePathExp + gainedExp;

    while (level < kMaxPathLevel) {
      final req = pathExpRequired(level);
      if (exp >= req) {
        exp = exp - req;
        level++;
      } else {
        break;
      }
    }
    if (level >= kMaxPathLevel) {
      level = kMaxPathLevel;
      exp = BigNum.zero;
    }

    return OfflineProjectionResult(
      clockRollbackDetected: false,
      wasCappedAtMax: wasCappedAtMax,
      shouldShowModal: elapsed >= kMinOfflineModalSeconds,
      elapsedSeconds: elapsed,
      newFloor: floor,
      newHighestFloor: highestFloor,
      newFloorKills: floorKills,
      newAutoAdvance: autoAdvance,
      bossesDefeated: bossesDefeated,
      hitBossWall: hitBossWall,
      blockedBossFloor: blockedBossFloor,
      gainedMaterial: finalMaterial,
      gainedGold: finalGold,
      gainedExp: gainedExp,
      newPathLevel: level,
      newPathExp: exp,
      newlyMastered: !input.activePathMastered && level >= kMaxPathLevel,
    );
  }
}
