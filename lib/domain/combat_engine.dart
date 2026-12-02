import 'dart:math' as math;

import 'bignum.dart';
import 'combat_state.dart';
import 'formulas.dart';
import 'path_catalog.dart';
import 'path_id.dart';

class TickResult {
  const TickResult({
    required this.state,
    this.didCrit = false,
    this.didMilestone = false,
    this.didLevelUp = false,
  });

  final CombatState state;
  final bool didCrit;
  final bool didMilestone;
  final bool didLevelUp;
}

/// Pure, deterministic 20 Hz combat simulation and state reducer (`specs.md §5`).
class CombatEngine {
  const CombatEngine._();

  static const double _maxTickDt = 0.25;
  static const double _tickEpsilon = 1e-9;
  static const double _warriorExecuteThreshold = 0.18;
  static const double _scribeBossHpFactor = 0.75;
  static const double _cookRampPerHit = 0.012;
  static const double _cookRampCap = 2.0;
  static const int _maxCookRampStacks = 200;
  static const double _cookSurgeDuration = 12.0;
  static const double _cookSurgeApsMult = 1.75;
  static const double _rogueBaseApsMult = 1.4;
  static const double _rogueFlurryCritMult = 4.0;
  static const int _rogueFlurryInterval = 5;
  static const double _mageNonMageBurnRatio = 0.10;
  static const double _mageDotRampPerSec = 2.5;
  static const double _statCostGrowthRate = 1.12;
  static const double _statCostGrowthDelta = 0.12;
  static final double _log10CostGrowth =
      math.log(_statCostGrowthRate) / math.ln10;

  /// Spawns a fresh enemy or boss for `state.currentFloor`.
  ///
  /// Applies Scribe's Palimpsest Scrape (`-25%` boss max HP) at encounter start.
  static CombatState spawnEnemyForFloor(
    CombatState state, {
    bool resetFloorTimers = false,
  }) {
    final boss = isBossFloor(state.currentFloor);
    var maxHp = boss
        ? bossHealth(state.currentFloor)
        : mobHealth(state.currentFloor);
    if (boss && state.equippedUltimates.contains(PathId.scribe)) {
      maxHp = maxHp.scale(_scribeBossHpFactor);
    }

    return state.copyWith(
      enemyMaxHp: maxHp,
      enemyCurrentHp: maxHp,
      isBossEncounter: boss,
      bossTimerRemaining: boss ? kBossTimerSeconds : 0.0,
      bossElapsedSeconds: 0.0,
      floorCombatSeconds: resetFloorTimers ? 0.0 : state.floorCombatSeconds,
      attackAccumulator: resetFloorTimers ? 0.0 : state.attackAccumulator,
      dotAccumulator: 0.0,
      dotActive: false,
      cookRampStacks: resetFloorTimers ? 0 : state.cookRampStacks,
    );
  }

  /// Estimates sustained effective DPS (excluding boss-only opening surge and
  /// boss armor mitigation so cached DPS composes cleanly with offline projection).
  static BigNum estimateEffectiveDps(CombatState state) {
    final ultimates = state.equippedUltimates;
    final strikeBase = _strikeBase(state);
    final resonance = globalResonance(state.masteredCount);
    final aps = _sustainedAps(state);
    final critMult = _critMultiplier(state);

    final normalCritEv = (1.0 - kBaseCritChance) + kBaseCritChance * critMult;
    final critEv = ultimates.contains(PathId.rogue)
        ? ((_rogueFlurryInterval - 1) * normalCritEv +
                  _rogueFlurryCritMult * critMult) /
              _rogueFlurryInterval
        : normalCritEv;

    final directDps = (strikeBase * resonance).scale(aps * critEv);

    final BigNum dotDps;
    if (state.activePath == PathId.mage) {
      final dotRate = 1.0 + 0.15 * state.activePathProgress.statLevel;
      final dotRamp = ultimates.contains(PathId.mage)
          ? (1.0 + _mageDotRampPerSec * state.floorCombatSeconds)
          : 1.0;
      dotDps = (strikeBase * resonance).scale(dotRate * dotRamp);
    } else if (ultimates.contains(PathId.mage)) {
      final dotRamp = 1.0 + _mageDotRampPerSec * state.floorCombatSeconds;
      dotDps = (strikeBase * resonance).scale(_mageNonMageBurnRatio * dotRamp);
    } else {
      dotDps = BigNum.zero;
    }

    return directDps + dotDps;
  }

  /// Material cost for the next single stat level on the active Path.
  static BigNum nextStatCost(CombatState state) {
    return statUpgradeCost(
      state.activePathProgress.statLevel,
      costMultiplier: state.costMultiplier,
    );
  }

  /// Computes affordable levels and exact geometric-series cost in O(1).
  static ({int levels, BigNum totalCost}) computeStatBulkBuy({
    required int currentStatLevel,
    required BigNum availableMaterial,
    required double costMultiplier,
    required StatBuyMode mode,
  }) {
    if (availableMaterial.isZero) {
      return (levels: 0, totalCost: BigNum.zero);
    }

    final firstCost = statUpgradeCost(
      currentStatLevel,
      costMultiplier: costMultiplier,
    );
    if (firstCost.isZero || availableMaterial < firstCost) {
      return (levels: 0, totalCost: BigNum.zero);
    }

    switch (mode) {
      case StatBuyMode.x1:
        return (levels: 1, totalCost: firstCost);

      case StatBuyMode.x10:
        final cost10 = _bulkStatCost(firstCost, 10);
        if (availableMaterial >= cost10) {
          return (levels: 10, totalCost: cost10);
        }
        return (levels: 0, totalCost: BigNum.zero);

      case StatBuyMode.max:
        // Solve cN * (1.12^k - 1) / 0.12 <= A in log10 space without double overflow.
        final scaledRatio = (availableMaterial / firstCost).scale(
          _statCostGrowthDelta,
        );
        final rhs = BigNum.one + scaledRatio;
        final log10Rhs = rhs.exponent + math.log(rhs.mantissa) / math.ln10;
        var k = math.max(1, (log10Rhs / _log10CostGrowth).floor());

        while (_bulkStatCost(firstCost, k + 1) <= availableMaterial) {
          k++;
        }
        while (k > 0 && _bulkStatCost(firstCost, k) > availableMaterial) {
          k--;
        }
        if (k <= 0) {
          return (levels: 0, totalCost: BigNum.zero);
        }
        return (levels: k, totalCost: _bulkStatCost(firstCost, k));
    }
  }

  /// Advances combat simulation by one fixed step (`dtSeconds` clamped to `[0, 0.25]`).
  static TickResult tick(
    CombatState state, {
    double dtSeconds = 0.05,
    int? nowEpochMs,
    bool Function(double chance)? critRoll,
  }) {
    final dt = dtSeconds.isFinite ? dtSeconds.clamp(0.0, _maxTickDt) : 0.0;
    if (dt <= 0.0) {
      return TickResult(state: state);
    }

    final nextTick = state.tickCount + 1;
    final epochMs = nowEpochMs ?? state.lastEpochMs;
    final ultimates = state.equippedUltimates;
    final strikeBase = _strikeBase(state);
    final resonance = globalResonance(state.masteredCount);
    final critMult = _critMultiplier(state);
    final effectiveArmor = state.isBossEncounter
        ? (bossArmorMitigation(state.currentFloor) - state.armorShred).clamp(
            0.0,
            0.60,
          )
        : 0.0;
    final armorFactor = 1.0 - effectiveArmor;

    var floorCombatSeconds = state.floorCombatSeconds + dt;
    var bossElapsedSeconds = state.isBossEncounter
        ? state.bossElapsedSeconds + dt
        : 0.0;
    var bossTimerRemaining = state.isBossEncounter
        ? math.max(0.0, state.bossTimerRemaining - dt)
        : 0.0;
    if (bossTimerRemaining <= _tickEpsilon) {
      bossTimerRemaining = 0.0;
    }

    final aps = _liveAps(
      state,
      bossElapsedAtTickStart: state.bossElapsedSeconds,
    );
    var attackAccumulator = state.attackAccumulator + dt * aps;
    var dotAccumulator = state.dotAccumulator;
    var dotActive = state.dotActive;
    var hitCounter = state.hitCounter;
    var cookRampStacks = state.cookRampStacks;
    var enemyCurrentHp = state.enemyCurrentHp;
    final enemyMaxHp = state.enemyMaxHp;
    var lastCritTick = state.lastCritTick;

    var didCrit = false;
    var didMilestone = false;
    var didLevelUp = false;
    var enemyKilled = false;

    final log = List<CombatLogEntry>.of(state.combatLog);

    void appendLog(LogTag tag, String message) {
      log.add(CombatLogEntry(tag: tag, message: message, tick: nextTick));
      if (log.length > kMaxCombatLogEntries) {
        log.removeRange(0, log.length - kMaxCombatLogEntries);
      }
    }

    // 1. Direct attack strikes
    while (attackAccumulator + _tickEpsilon >= 1.0 && !enemyCurrentHp.isZero) {
      attackAccumulator = math.max(0.0, attackAccumulator - 1.0);
      hitCounter += 1;

      final isFlurry =
          ultimates.contains(PathId.rogue) &&
          (hitCounter % _rogueFlurryInterval == 0);
      final isCrit =
          isFlurry ||
          (critRoll != null
              ? critRoll(kBaseCritChance)
              : _defaultCritRoll(
                  kBaseCritChance,
                  nextTick,
                  hitCounter,
                  state.currentFloor,
                ));

      final mult = isFlurry
          ? critMult * _rogueFlurryCritMult
          : (isCrit ? critMult : 1.0);
      final damage = (strikeBase * resonance).scale(mult * armorFactor);
      enemyCurrentHp = enemyCurrentHp - damage;

      if (isCrit) {
        didCrit = true;
        lastCritTick = nextTick;
        appendLog(
          LogTag.crit,
          '${isFlurry ? 'FLURRY CRIT' : 'CRIT'} ${damage.formatCompact()}',
        );
      } else {
        final attackName = kPathCatalog[state.activePath]!.basicAttackName;
        appendLog(LogTag.hit, '$attackName ${damage.formatCompact()}');
      }

      if (state.activePath == PathId.cook &&
          cookRampStacks < _maxCookRampStacks) {
        cookRampStacks += 1;
      }

      if (state.activePath == PathId.mage || ultimates.contains(PathId.mage)) {
        dotActive = true;
      }

      if (!enemyCurrentHp.isZero &&
          ultimates.contains(PathId.warrior) &&
          enemyCurrentHp < enemyMaxHp.scale(_warriorExecuteThreshold)) {
        enemyCurrentHp = BigNum.zero;
        appendLog(
          LogTag.exec,
          "Executioner's Weight executes target (<18% HP)",
        );
      }

      if (enemyCurrentHp.isZero) {
        enemyKilled = true;
        break;
      }
    }

    // 2. Continuous DoT ticks (bypasses Boss Armor)
    final hasDotSource =
        state.activePath == PathId.mage || ultimates.contains(PathId.mage);
    if (!enemyKilled && dotActive && hasDotSource) {
      final dotTickRate = state.activePath == PathId.mage
          ? 1.0 + 0.15 * state.activePathProgress.statLevel
          : 1.0;
      dotAccumulator += dt * dotTickRate;

      while (dotAccumulator + _tickEpsilon >= 1.0 && !enemyCurrentHp.isZero) {
        dotAccumulator = math.max(0.0, dotAccumulator - 1.0);
        final baseRatio = state.activePath == PathId.mage
            ? 1.0
            : _mageNonMageBurnRatio;
        final dotRamp = ultimates.contains(PathId.mage)
            ? (1.0 + _mageDotRampPerSec * floorCombatSeconds)
            : 1.0;
        final dotDamage = (strikeBase * resonance).scale(baseRatio * dotRamp);
        enemyCurrentHp = enemyCurrentHp - dotDamage;
        appendLog(LogTag.dot, 'Ink Burn ${dotDamage.formatCompact()}');

        if (!enemyCurrentHp.isZero &&
            ultimates.contains(PathId.warrior) &&
            enemyCurrentHp < enemyMaxHp.scale(_warriorExecuteThreshold)) {
          enemyCurrentHp = BigNum.zero;
          appendLog(
            LogTag.exec,
            "Executioner's Weight executes target (<18% HP)",
          );
        }

        if (enemyCurrentHp.isZero) {
          enemyKilled = true;
          break;
        }
      }
    }

    var nextState = state.copyWith(
      lastEpochMs: epochMs,
      enemyCurrentHp: enemyCurrentHp,
      bossTimerRemaining: bossTimerRemaining,
      bossElapsedSeconds: bossElapsedSeconds,
      floorCombatSeconds: floorCombatSeconds,
      attackAccumulator: attackAccumulator,
      dotAccumulator: dotAccumulator,
      dotActive: dotActive,
      hitCounter: hitCounter,
      cookRampStacks: cookRampStacks,
      tickCount: nextTick,
      lastCritTick: lastCritTick,
      combatLog: List<CombatLogEntry>.unmodifiable(log),
    );

    // 3. Kill resolution: drops, EXP/mastery, floor advancement, next spawn
    if (enemyKilled) {
      final wasBoss = state.isBossEncounter;
      final killedFloor = state.currentFloor;
      final activePath = state.activePath;

      final matDrop = floorMaterialDrop(
        killedFloor,
        isBoss: wasBoss,
        materialMultiplier: state.materialMultiplier,
      );
      final updatedMaterials = Map<String, BigNum>.of(state.materials);
      updatedMaterials[activePath.materialId] =
          (updatedMaterials[activePath.materialId] ?? BigNum.zero) + matDrop;

      final expDrop = mobExpDrop(killedFloor, isBoss: wasBoss);
      final updatedPaths = Map<PathId, PathProgressState>.of(state.paths);
      final currentProgress = updatedPaths[activePath]!;

      if (!currentProgress.isMastered &&
          currentProgress.level < kMaxPathLevel) {
        var level = currentProgress.level;
        var exp = currentProgress.exp + expDrop;
        while (level < kMaxPathLevel) {
          final req = pathExpRequired(level);
          if (exp >= req) {
            exp = exp - req;
            level++;
            didLevelUp = true;
          } else {
            break;
          }
        }
        var isMastered = currentProgress.isMastered;
        int? masteredAt = currentProgress.masteredAtEpochMs;
        if (level >= kMaxPathLevel) {
          level = kMaxPathLevel;
          exp = BigNum.zero;
          isMastered = true;
          masteredAt = epochMs;
          didMilestone = true;
          appendLog(
            LogTag.mastery,
            '${activePath.displayName} MASTERED Lv. 100 — '
            '${kPathCatalog[activePath]!.ultimateName} unlocked!',
          );
        }
        updatedPaths[activePath] = currentProgress.copyWith(
          level: level,
          exp: exp,
          isMastered: isMastered,
          masteredAtEpochMs: masteredAt,
        );
      }

      var currentFloor = killedFloor;
      var highestFloor = state.highestFloor;
      var floorKills = state.floorKills;
      var resetFloorTimers = false;

      if (wasBoss) {
        appendLog(
          LogTag.boss,
          'Boss F$killedFloor defeated! +${matDrop.formatCompact()} '
          '${activePath.materialName}',
        );
        final prevHighest = highestFloor;
        currentFloor = killedFloor + 1;
        floorKills = 0;
        highestFloor = math.max(highestFloor, currentFloor);
        resetFloorTimers = true;
        if (_crossedSocketMilestone(prevHighest, highestFloor) ||
            kSocketUnlockFloors.contains(killedFloor)) {
          didMilestone = true;
        }
      } else {
        final nextKills = floorKills + 1;
        appendLog(
          LogTag.kill,
          'F$killedFloor ($nextKills/$kKillsPerFloor) '
          '+${matDrop.formatCompact()} ${activePath.materialName}',
        );
        if (nextKills >= kKillsPerFloor) {
          if (state.autoAdvance) {
            final prevHighest = highestFloor;
            currentFloor = killedFloor + 1;
            floorKills = 0;
            highestFloor = math.max(highestFloor, currentFloor);
            resetFloorTimers = true;
            if (_crossedSocketMilestone(prevHighest, highestFloor)) {
              didMilestone = true;
            }
          } else {
            floorKills = 0;
          }
        } else {
          floorKills = nextKills;
        }
      }

      nextState = nextState.copyWith(
        currentFloor: currentFloor,
        highestFloor: highestFloor,
        floorKills: floorKills,
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
        materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
        combatLog: List<CombatLogEntry>.unmodifiable(log),
      );
      nextState = spawnEnemyForFloor(
        nextState,
        resetFloorTimers: resetFloorTimers,
      );
    } else if (state.isBossEncounter && bossTimerRemaining <= 0.0) {
      // 4. Boss 30s timer expired -> fallback to F - 1 and Farm Lock
      final failedFloor = state.currentFloor;
      final fallbackFloor = math.max(1, failedFloor - 1);
      appendLog(
        LogTag.warning,
        '[!] Boss F$failedFloor timed out — fallback to F$fallbackFloor '
        '(Farm Lock)',
      );
      nextState = nextState.copyWith(
        currentFloor: fallbackFloor,
        floorKills: 0,
        autoAdvance: false,
        combatLog: List<CombatLogEntry>.unmodifiable(log),
      );
      nextState = spawnEnemyForFloor(nextState, resetFloorTimers: true);
    }

    return TickResult(
      state: nextState,
      didCrit: didCrit,
      didMilestone: didMilestone,
      didLevelUp: didLevelUp,
    );
  }

  /// Switches the active Path freely with zero currency cost or progress loss.
  static CombatState switchPath(CombatState state, PathId targetPath) {
    if (state.activePath == targetPath) return state;
    return state.copyWith(
      activePath: targetPath,
      attackAccumulator: 0.0,
      dotAccumulator: 0.0,
      dotActive: false,
      hitCounter: 0,
      cookRampStacks: 0,
    );
  }

  /// Upgrades the active Path's scaled stat using its dedicated material.
  static CombatState upgradeActiveStat(CombatState state, StatBuyMode mode) {
    final active = state.activePath;
    final progress = state.activePathProgress;
    final buy = computeStatBulkBuy(
      currentStatLevel: progress.statLevel,
      availableMaterial: state.activeMaterialAmount,
      costMultiplier: state.costMultiplier,
      mode: mode,
    );
    if (buy.levels <= 0) return state;

    final updatedMaterials = Map<String, BigNum>.of(state.materials);
    updatedMaterials[active.materialId] =
        (updatedMaterials[active.materialId] ?? BigNum.zero) - buy.totalCost;

    final updatedPaths = Map<PathId, PathProgressState>.of(state.paths);
    updatedPaths[active] = progress.copyWith(
      statLevel: progress.statLevel + buy.levels,
    );

    return state.copyWith(
      materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
      paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
    );
  }

  /// Toggles Auto-Advance vs. Farm Lock on regular floors.
  static CombatState toggleAutoAdvance(CombatState state) {
    return state.copyWith(autoAdvance: !state.autoAdvance);
  }

  /// Re-engages an unlocked Boss floor (`F % 10 == 0`) with a fresh 30.0s trial.
  static CombatState retryBoss(CombatState state) {
    final int targetBossFloor;
    if (isBossFloor(state.currentFloor)) {
      targetBossFloor = state.currentFloor;
    } else if (isBossFloor(state.currentFloor + 1) &&
        state.highestFloor >= state.currentFloor + 1) {
      targetBossFloor = state.currentFloor + 1;
    } else {
      return state;
    }

    final updated = state.copyWith(
      currentFloor: targetBossFloor,
      highestFloor: math.max(state.highestFloor, targetBossFloor),
      floorKills: 0,
      autoAdvance: true,
    );
    return spawnEnemyForFloor(updated, resetFloorTimers: true);
  }

  /// Equips or clears a Mastered Ultimate in a Discipline Socket.
  ///
  /// Enforces socket floor unlock, Path mastery (`isMastered`), and zero duplicates.
  static CombatState equipSocket(
    CombatState state,
    int socketIndex,
    PathId? ultimate,
  ) {
    if (socketIndex < 0 || socketIndex >= state.sockets.length) return state;
    if (!isSocketUnlocked(socketIndex, state.highestFloor)) return state;

    if (ultimate != null) {
      if (!(state.paths[ultimate]?.isMastered ?? false)) return state;
      for (var i = 0; i < state.sockets.length; i++) {
        if (i != socketIndex && state.sockets[i] == ultimate) {
          return state;
        }
      }
    }

    if (state.sockets[socketIndex] == ultimate) return state;
    final nextSockets = List<PathId?>.of(state.sockets);
    nextSockets[socketIndex] = ultimate;
    return state.copyWith(sockets: List<PathId?>.unmodifiable(nextSockets));
  }

  /// Independently toggles visibility of a Signature Brush layer in the wardrobe.
  static CombatState toggleStrokeVisibility(
    CombatState state,
    String strokeId,
  ) {
    final idx = state.strokes.indexWhere((s) => s.strokeId == strokeId);
    if (idx < 0) return state;
    final nextStrokes = List<StrokeLayerState>.of(state.strokes);
    nextStrokes[idx] = nextStrokes[idx].copyWith(
      isVisible: !nextStrokes[idx].isVisible,
    );
    return state.copyWith(
      strokes: List<StrokeLayerState>.unmodifiable(nextStrokes),
    );
  }

  /// Moves a Signature Brush layer to [newDrawOrder] and normalizes draw orders `0..n-1`.
  static CombatState reorderStroke(
    CombatState state,
    String strokeId,
    int newDrawOrder,
  ) {
    final sorted = List<StrokeLayerState>.of(state.strokes)
      ..sort((a, b) => a.drawOrder.compareTo(b.drawOrder));
    final currentIndex = sorted.indexWhere((s) => s.strokeId == strokeId);
    if (currentIndex < 0) return state;

    final clampedTarget = newDrawOrder.clamp(0, sorted.length - 1);
    if (clampedTarget == currentIndex) return state;

    final moved = sorted.removeAt(currentIndex);
    sorted.insert(clampedTarget, moved);

    final normalized = <StrokeLayerState>[
      for (var i = 0; i < sorted.length; i++) sorted[i].copyWith(drawOrder: i),
    ];
    return state.copyWith(
      strokes: List<StrokeLayerState>.unmodifiable(normalized),
    );
  }

  /// Geometric series sum for Warrior's `+8 * 1.04^k` per stat level:
  /// `sum_{k=0}^{N-1} 8 * 1.04^k = 200 * (1.04^N - 1)`.
  static BigNum _strikeBase(CombatState state) {
    final base = BigNum.fromDouble(kBaseStrike);
    if (state.activePath != PathId.warrior) return base;
    final n = state.activePathProgress.statLevel;
    if (n <= 0) return base;
    final bonus = (BigNum.powBase(1.04, n) - BigNum.one).scale(200.0);
    return base + bonus;
  }

  static double _critMultiplier(CombatState state) {
    if (state.activePath != PathId.rogue) return kBaseCritMult;
    return kBaseCritMult + 0.15 * state.activePathProgress.statLevel;
  }

  static double _sustainedAps(CombatState state) {
    var aps = kBaseAps;
    if (state.activePath == PathId.rogue) {
      aps *= _rogueBaseApsMult;
    } else if (state.activePath == PathId.cook) {
      final perHit = _cookRampPerHit * (1 + state.activePathProgress.statLevel);
      final rampBonus = math.min(_cookRampCap, state.cookRampStacks * perHit);
      aps *= 1.0 + rampBonus;
    }
    return aps;
  }

  static double _liveAps(
    CombatState state, {
    required double bossElapsedAtTickStart,
  }) {
    var aps = _sustainedAps(state);
    if (state.isBossEncounter &&
        bossElapsedAtTickStart < _cookSurgeDuration &&
        state.equippedUltimates.contains(PathId.cook)) {
      aps *= _cookSurgeApsMult;
    }
    return aps;
  }

  static BigNum _bulkStatCost(BigNum firstCost, int count) {
    if (count <= 0) return BigNum.zero;
    if (count == 1) return firstCost;
    final factor = (BigNum.powBase(_statCostGrowthRate, count) - BigNum.one)
        .scale(1.0 / _statCostGrowthDelta);
    return firstCost * factor;
  }

  static bool _crossedSocketMilestone(int prevHighest, int nextHighest) {
    for (final milestone in kSocketUnlockFloors) {
      if (prevHighest < milestone && nextHighest >= milestone) {
        return true;
      }
    }
    return false;
  }

  static bool _defaultCritRoll(double chance, int tick, int hit, int floor) {
    if (chance <= 0.0) return false;
    if (chance >= 1.0) return true;
    var x = (tick * 0x9E3779B1) ^ (hit * 0x85EBCA6B) ^ (floor * 0xC2B2AE35);
    x = ((x ^ (x >> 16)) * 0x45D9F3B) & 0x7FFFFFFF;
    x = (x ^ (x >> 16)) & 0x7FFFFFFF;
    return (x / 0x80000000) < chance;
  }
}
