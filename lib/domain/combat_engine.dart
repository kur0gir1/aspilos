import 'dart:math' as math;

import 'artifact.dart';
import 'bignum.dart';
import 'combat_state.dart';
import 'currencies.dart';
import 'floating_damage_number.dart';
import 'formulas.dart';
import 'path_catalog.dart';
import 'path_id.dart';

class TickResult {
  const TickResult({
    required this.state,
    this.didCrit = false,
    this.didMilestone = false,
    this.didLevelUp = false,
    this.droppedArtifact,
  });

  final CombatState state;
  final bool didCrit;
  final bool didMilestone;
  final bool didLevelUp;
  final ArtifactItem? droppedArtifact;
}

/// Pure, deterministic 20 Hz combat simulation and state reducer (`specs.md §5`).
class CombatEngine {
  const CombatEngine._();

  static const double _maxTickDt = 0.25;
  static const double _tickEpsilon = 1e-9;
  static const double _deathFadeDurationSec = 0.25;
  static const double _warriorExecuteThreshold = 0.18;
  static const double _scribeBossHpFactor = 0.75;
  static const double _cookRampPerHit = 0.012;
  static const double _cookRampCap = 2.0;
  static const int _maxCookRampStacks = 200;
  static const double _cookSurgeDuration = 12.0;
  static const double _cookSurgeApsMult = 1.75;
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
  /// Applies Scribe's Palimpsest Scrape (`-25%` boss max HP) at encounter start
  /// and Boss Timer Shrine extensions.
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

    final bossLimit = state.statSummary.bossTimerSeconds;
    return state.copyWith(
      enemyMaxHp: maxHp,
      enemyCurrentHp: maxHp,
      isBossEncounter: boss,
      bossTimerRemaining: boss ? bossLimit : 0.0,
      bossElapsedSeconds: 0.0,
      floorCombatSeconds: resetFloorTimers ? 0.0 : state.floorCombatSeconds,
      attackAccumulator: resetFloorTimers ? 0.0 : state.attackAccumulator,
      dotAccumulator: 0.0,
      dotActive: false,
      cookRampStacks: resetFloorTimers ? 0 : state.cookRampStacks,
    );
  }

  /// Estimates sustained effective DPS combining Path level-up growth, Gold
  /// upgrades, equipped artifacts, 2pc/4pc sets, shrines, and Resonance.
  static BigNum estimateEffectiveDps(CombatState state) {
    final summary = state.statSummary;
    if (state.activePath != PathId.cook || state.cookRampStacks <= 0) {
      return summary.effectiveDps;
    }
    final perHit = _cookRampPerHit * (1 + state.activePathProgress.statLevel);
    final rampBonus = math.min(_cookRampCap, state.cookRampStacks * perHit);
    return summary.effectiveDps.scale(1.0 + rampBonus);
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
    double Function()? dropRoll,
  }) {
    final dt = dtSeconds.isFinite ? dtSeconds.clamp(0.0, _maxTickDt) : 0.0;
    if (dt <= 0.0) {
      return TickResult(state: state);
    }

    final nextTick = state.tickCount + 1;
    final epochMs = nowEpochMs ?? state.lastEpochMs;
    final ultimates = state.equippedUltimates;
    final summary = state.statSummary;

    final scaledStrike = summary.totalFlatStrike.scale(
      1.0 + summary.strikePercentBonus,
    );
    final resonance = summary.globalResonance;
    final bossBonusFactor = state.isBossEncounter
        ? summary.bossDamageMult
        : 1.0;
    final critChance = summary.critChance;
    final critMult = summary.critMultiplier;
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
      baseSummaryAps: summary.attackSpeed,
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
    var nextDamageSeq = state.nextDamageSeq;
    var nextArtifactSeq = state.nextArtifactSeq;

    var deathProgress = state.enemyDeathProgress;
    if (deathProgress > 0.0) {
      deathProgress += dt / _deathFadeDurationSec;
      if (deathProgress >= 1.0) {
        deathProgress = 0.0;
      }
    }

    var hitShake = math.max(0.0, state.hitShakeIntensity - dt * 6.0);

    // Age existing floating damage numbers and drop expired ones.
    final damages = <FloatingDamageNumber>[
      for (final d in state.floatingDamages)
        if (d.ageSeconds + dt < FloatingDamageNumber.maxLifetimeSeconds)
          d.copyWith(ageSeconds: d.ageSeconds + dt),
    ];

    void addFloatingDamage(
      String text, {
      bool isCrit = false,
      bool isDot = false,
      bool isExecute = false,
    }) {
      final seq = nextDamageSeq++;
      final jitter = ((seq * 37) % 19 - 9) / 9.0; // deterministic [-1.0..1.0]
      damages.add(
        FloatingDamageNumber(
          id: seq,
          text: text,
          isCrit: isCrit,
          isDot: isDot,
          isExecute: isExecute,
          ageSeconds: 0.0,
          horizontalJitter: jitter,
        ),
      );
      if (damages.length > kMaxFloatingDamages) {
        damages.removeRange(0, damages.length - kMaxFloatingDamages);
      }
    }

    var didCrit = false;
    var didMilestone = false;
    var didLevelUp = false;
    var enemyKilled = false;
    ArtifactItem? droppedArtifact;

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
              ? critRoll(critChance)
              : _defaultCritRoll(
                  critChance,
                  nextTick,
                  hitCounter,
                  state.currentFloor,
                ));

      final mult = isFlurry
          ? critMult * _rogueFlurryCritMult
          : (isCrit ? critMult : 1.0);
      final damage = (scaledStrike * resonance).scale(
        mult * armorFactor * bossBonusFactor,
      );
      enemyCurrentHp = enemyCurrentHp - damage;

      if (isCrit) {
        didCrit = true;
        lastCritTick = nextTick;
        hitShake = 1.0;
        addFloatingDamage('${damage.formatCompact()}!', isCrit: true);
        appendLog(
          LogTag.crit,
          '${isFlurry ? 'FLURRY CRIT' : 'CRIT'} ${damage.formatCompact()}',
        );
      } else {
        hitShake = math.max(hitShake, 0.45);
        addFloatingDamage(damage.formatCompact());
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
        addFloatingDamage('EXEC!', isExecute: true);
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
        final dotDamage = (scaledStrike * resonance).scale(
          baseRatio * dotRamp * bossBonusFactor,
        );
        enemyCurrentHp = enemyCurrentHp - dotDamage;
        addFloatingDamage(dotDamage.formatCompact(), isDot: true);
        appendLog(LogTag.dot, 'Ink Burn ${dotDamage.formatCompact()}');

        if (!enemyCurrentHp.isZero &&
            ultimates.contains(PathId.warrior) &&
            enemyCurrentHp < enemyMaxHp.scale(_warriorExecuteThreshold)) {
          enemyCurrentHp = BigNum.zero;
          addFloatingDamage('EXEC!', isExecute: true);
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
      floatingDamages: List<FloatingDamageNumber>.unmodifiable(damages),
      enemyDeathProgress: deathProgress,
      hitShakeIntensity: hitShake,
      nextDamageSeq: nextDamageSeq,
    );

    // 3. Kill resolution: drops, currencies, artifact loot, EXP/mastery, floor advancement
    if (enemyKilled) {
      final wasBoss = state.isBossEncounter;
      final killedFloor = state.currentFloor;
      final activePath = state.activePath;

      final matDrop = floorMaterialDrop(
        killedFloor,
        isBoss: wasBoss,
        materialMultiplier: summary.materialMultiplier,
      );
      final updatedMaterials = Map<String, BigNum>.of(state.materials);
      updatedMaterials[activePath.materialId] =
          (updatedMaterials[activePath.materialId] ?? BigNum.zero) + matDrop;

      final earnedGold = goldDrop(
        killedFloor,
        isBoss: wasBoss,
        goldMultiplier: summary.goldMultiplier,
      );
      var updatedGold = state.gold + earnedGold;
      var updatedDust = state.inkDust;
      var updatedSeals = state.bossSeals;
      var updatedReforge = state.reforgeStones;

      if (wasBoss) {
        updatedSeals += 1;
        if (killedFloor >= 100 || killedFloor % 20 == 0) {
          updatedReforge += 1;
        }
      }

      // Deterministic artifact drop check
      final updatedBag = List<ArtifactItem>.of(state.artifactBag);
      final effectiveDropChance =
          (wasBoss
                  ? summary.artifactDropChance * 2.5
                  : summary.artifactDropChance)
              .clamp(0.0, 1.0);
      final roll = dropRoll != null
          ? dropRoll()
          : _deterministicRoll(nextTick, hitCounter, killedFloor);

      if (roll < effectiveDropChance) {
        final seq = nextArtifactSeq++;
        final seed =
            (killedFloor * 0x9E3779B1) ^
            (seq * 0x85EBCA6B) ^
            (nextTick * 0xC2B2AE35);
        final rolled = ArtifactGenerator.rollFromFloor(
          floor: killedFloor,
          setPath: activePath,
          random: math.Random(seed),
          id: 'art_${epochMs}_$seq',
        );
        droppedArtifact = rolled;

        final autoSalvage =
            state.autoSalvageRarity >= 0 &&
            rolled.rarity.tierIndex < state.autoSalvageRarity;
        if (autoSalvage || updatedBag.length >= kMaxArtifactBagCapacity) {
          final reward = ArtifactEnhancer.salvageReward(
            rolled,
            yieldMultiplier: summary.salvageYieldMultiplier,
          );
          updatedDust = updatedDust + reward.dust;
          updatedReforge += reward.reforgeStones;
        } else {
          updatedBag.add(rolled);
        }
      }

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

      final gainedDust = updatedDust > state.inkDust;
      nextState = nextState.copyWith(
        currentFloor: currentFloor,
        highestFloor: highestFloor,
        floorKills: floorKills,
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
        materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
        gold: updatedGold,
        inkDust: updatedDust,
        bossSeals: updatedSeals,
        reforgeStones: updatedReforge,
        artifactBag: List<ArtifactItem>.unmodifiable(updatedBag),
        nextArtifactSeq: nextArtifactSeq,
        enemyDeathProgress: 0.01,
        combatLog: List<CombatLogEntry>.unmodifiable(log),
      );
      if (gainedDust && nextState.autoUpgradeArtifacts) {
        nextState = _applyAutoUpgrade(nextState);
      }
      nextState = spawnEnemyForFloor(
        nextState,
        resetFloorTimers: resetFloorTimers,
      );
    } else if (state.isBossEncounter && bossTimerRemaining <= 0.0) {
      // 4. Boss timer expired -> fallback to F - 1 and Farm Lock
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
      droppedArtifact: droppedArtifact,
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

  /// Upgrades a universal Gold Base Stat (`BaseStatType`).
  static CombatState upgradeBaseStat(CombatState state, BaseStatType stat) {
    final currentLevel = state.baseStatLevels[stat] ?? 0;
    final cost = stat.costForLevel(currentLevel);
    if (cost.isZero || state.gold < cost) return state;

    final updatedLevels = Map<BaseStatType, int>.of(state.baseStatLevels);
    updatedLevels[stat] = currentLevel + 1;

    return state.copyWith(
      gold: state.gold - cost,
      baseStatLevels: Map<BaseStatType, int>.unmodifiable(updatedLevels),
    );
  }

  /// Upgrades a permanent Boss Seal account shrine (`ShrineType`).
  static CombatState upgradeShrine(CombatState state, ShrineType shrine) {
    final currentLevel = state.shrineLevels[shrine] ?? 0;
    final cost = shrine.sealCostForLevel(currentLevel);
    if (cost <= 0 || state.bossSeals < cost) return state;

    final updated = Map<ShrineType, int>.of(state.shrineLevels);
    updated[shrine] = currentLevel + 1;

    return state.copyWith(
      bossSeals: state.bossSeals - cost,
      shrineLevels: Map<ShrineType, int>.unmodifiable(updated),
    );
  }

  /// Equips a class-matching artifact from the bag into its slot on the active Path
  /// (swapping any displaced piece back to bag). Off-class items are rejected.
  static CombatState equipArtifact(CombatState state, String artifactId) {
    final bagIdx = state.artifactBag.indexWhere((a) => a.id == artifactId);
    if (bagIdx < 0) return state;

    final item = state.artifactBag[bagIdx];
    if (item.setPath != state.activePath) return state;

    final nextBag = List<ArtifactItem>.of(state.artifactBag)..removeAt(bagIdx);
    final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(
      state.equippedArtifacts,
    );

    final displaced = nextEquipped[item.slot];
    if (displaced != null) {
      nextBag.add(displaced.copyWith(clearEquippedSlot: true));
    }
    nextEquipped[item.slot] = item.copyWith(equippedSlot: item.slot);

    final updated = state.copyWith(
      equippedArtifactsByPath: _withPathLoadout(
        state,
        state.activePath,
        nextEquipped,
      ),
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
    return _applyAutoUpgrade(updated);
  }

  /// Unequips an artifact from [slot] on the active Path into the bag when space remains.
  static CombatState unequipArtifact(CombatState state, ArtifactSlot slot) {
    final item = state.equippedArtifacts[slot];
    if (item == null || state.artifactBag.length >= kMaxArtifactBagCapacity) {
      return state;
    }

    final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(
      state.equippedArtifacts,
    );
    nextEquipped[slot] = null;
    final nextBag = List<ArtifactItem>.of(state.artifactBag)
      ..add(item.copyWith(clearEquippedSlot: true));

    return state.copyWith(
      equippedArtifactsByPath: _withPathLoadout(
        state,
        state.activePath,
        nextEquipped,
      ),
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
  }

  /// Equips the highest-[ArtifactItem.powerScore] item for each slot among the
  /// active class's bagged and currently equipped artifacts.
  static CombatState equipBestArtifacts(CombatState state) {
    final active = state.activePath;
    final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(
      state.equippedArtifacts,
    );
    final nextBag = List<ArtifactItem>.of(state.artifactBag);
    var changed = false;

    for (final slot in ArtifactSlot.values) {
      final current = nextEquipped[slot];
      var bestBagIndex = -1;
      var bestScore = current?.powerScore ?? double.negativeInfinity;

      for (var i = 0; i < nextBag.length; i++) {
        final candidate = nextBag[i];
        if (candidate.setPath != active || candidate.slot != slot) continue;
        if (candidate.powerScore > bestScore) {
          bestScore = candidate.powerScore;
          bestBagIndex = i;
        }
      }

      if (bestBagIndex >= 0) {
        final chosen = nextBag.removeAt(bestBagIndex);
        if (current != null) {
          nextBag.add(current.copyWith(clearEquippedSlot: true));
        }
        nextEquipped[slot] = chosen.copyWith(equippedSlot: slot);
        changed = true;
      }
    }

    if (!changed) return state;
    final updated = state.copyWith(
      equippedArtifactsByPath: _withPathLoadout(state, active, nextEquipped),
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
    return _applyAutoUpgrade(updated);
  }

  /// Enhances an equipped or bagged artifact by `+1` (up to `+20`) using Ink Dust.
  static CombatState enhanceArtifact(CombatState state, String artifactId) {
    for (final entry in state.equippedArtifactsByPath.entries) {
      for (final slot in ArtifactSlot.values) {
        final item = entry.value[slot];
        if (item != null && item.id == artifactId) {
          final cost = ArtifactEnhancer.enhanceCost(item);
          if (cost.isZero || state.inkDust < cost) return state;
          final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(entry.value);
          nextEquipped[slot] = ArtifactEnhancer.enhance(item);
          return state.copyWith(
            inkDust: state.inkDust - cost,
            equippedArtifactsByPath: _withPathLoadout(
              state,
              entry.key,
              nextEquipped,
            ),
          );
        }
      }
    }

    final bagIdx = state.artifactBag.indexWhere((a) => a.id == artifactId);
    if (bagIdx < 0) return state;
    final item = state.artifactBag[bagIdx];
    final cost = ArtifactEnhancer.enhanceCost(item);
    if (cost.isZero || state.inkDust < cost) return state;
    final nextBag = List<ArtifactItem>.of(state.artifactBag);
    nextBag[bagIdx] = ArtifactEnhancer.enhance(item);
    return state.copyWith(
      inkDust: state.inkDust - cost,
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
  }

  /// Reforges substats & unique effect on an unlocked White/Black/Rainbow item (`1` Reforge Stone).
  static CombatState reforgeArtifact(
    CombatState state,
    String artifactId, {
    math.Random? random,
  }) {
    if (state.reforgeStones <= 0) return state;
    final rng =
        random ??
        math.Random(
          state.tickCount ^ artifactId.hashCode ^ state.reforgeStones,
        );

    for (final entry in state.equippedArtifactsByPath.entries) {
      for (final slot in ArtifactSlot.values) {
        final item = entry.value[slot];
        if (item != null && item.id == artifactId) {
          if (item.isLocked || !item.rarity.hasUniqueEffect) return state;
          final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(entry.value);
          nextEquipped[slot] = ArtifactEnhancer.reforge(item, rng);
          return state.copyWith(
            reforgeStones: state.reforgeStones - 1,
            equippedArtifactsByPath: _withPathLoadout(
              state,
              entry.key,
              nextEquipped,
            ),
          );
        }
      }
    }

    final bagIdx = state.artifactBag.indexWhere((a) => a.id == artifactId);
    if (bagIdx < 0) return state;
    final item = state.artifactBag[bagIdx];
    if (item.isLocked || !item.rarity.hasUniqueEffect) return state;
    final nextBag = List<ArtifactItem>.of(state.artifactBag);
    nextBag[bagIdx] = ArtifactEnhancer.reforge(item, rng);
    return state.copyWith(
      reforgeStones: state.reforgeStones - 1,
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
  }

  /// Toggles lock protection on an equipped or bagged artifact.
  static CombatState toggleArtifactLock(CombatState state, String artifactId) {
    for (final entry in state.equippedArtifactsByPath.entries) {
      for (final slot in ArtifactSlot.values) {
        final item = entry.value[slot];
        if (item != null && item.id == artifactId) {
          final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(entry.value);
          nextEquipped[slot] = item.copyWith(isLocked: !item.isLocked);
          return state.copyWith(
            equippedArtifactsByPath: _withPathLoadout(
              state,
              entry.key,
              nextEquipped,
            ),
          );
        }
      }
    }

    final bagIdx = state.artifactBag.indexWhere((a) => a.id == artifactId);
    if (bagIdx < 0) return state;
    final nextBag = List<ArtifactItem>.of(state.artifactBag);
    nextBag[bagIdx] = nextBag[bagIdx].copyWith(
      isLocked: !nextBag[bagIdx].isLocked,
    );
    return state.copyWith(
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
  }

  /// Salvages a single unlocked bag artifact for Ink Dust (+ Violet+ Reforge Stones).
  static CombatState salvageArtifact(CombatState state, String artifactId) {
    final bagIdx = state.artifactBag.indexWhere((a) => a.id == artifactId);
    if (bagIdx < 0) return state;
    final item = state.artifactBag[bagIdx];
    if (item.isLocked) return state;

    final reward = ArtifactEnhancer.salvageReward(
      item,
      yieldMultiplier: state.statSummary.salvageYieldMultiplier,
    );
    final nextBag = List<ArtifactItem>.of(state.artifactBag)..removeAt(bagIdx);
    final updated = state.copyWith(
      inkDust: state.inkDust + reward.dust,
      reforgeStones: state.reforgeStones + reward.reforgeStones,
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
    );
    return _applyAutoUpgrade(updated);
  }

  /// Salvages every unlocked, unequipped artifact in the bag belonging to the active class.
  static CombatState salvageAllUnlocked(CombatState state) {
    final active = state.activePath;
    final yieldMult = state.statSummary.salvageYieldMultiplier;
    var dust = state.inkDust;
    var stones = state.reforgeStones;
    final kept = <ArtifactItem>[];
    var salvagedAny = false;

    for (final item in state.artifactBag) {
      if (item.setPath != active || item.isLocked) {
        kept.add(item);
      } else {
        salvagedAny = true;
        final reward = ArtifactEnhancer.salvageReward(
          item,
          yieldMultiplier: yieldMult,
        );
        dust = dust + reward.dust;
        stones += reward.reforgeStones;
      }
    }
    if (!salvagedAny) return state;

    final updated = state.copyWith(
      inkDust: dust,
      reforgeStones: stones,
      artifactBag: List<ArtifactItem>.unmodifiable(kept),
    );
    return _applyAutoUpgrade(updated);
  }

  /// Sets the Auto-Salvage threshold (`-1` off, or `0..9` rarity tier index).
  static CombatState setAutoSalvageRarity(CombatState state, int tierIndex) {
    final normalized = tierIndex < 0 ? -1 : tierIndex.clamp(0, 9);
    if (state.autoSalvageRarity == normalized) return state;
    return state.copyWith(autoSalvageRarity: normalized);
  }

  /// Toggles automatic Ink Dust enhancement of the active class's equipped artifacts.
  static CombatState setAutoUpgradeArtifacts(CombatState state, bool enabled) {
    if (state.autoUpgradeArtifacts == enabled) return state;
    final updated = state.copyWith(autoUpgradeArtifacts: enabled);
    return enabled ? _applyAutoUpgrade(updated) : updated;
  }

  /// Sets the persisted Specialty Stat buy mode (`1x`, `10x`, or `Max`).
  static CombatState setSpecialtyBuyMode(CombatState state, StatBuyMode mode) {
    if (state.specialtyBuyMode == mode) return state;
    return state.copyWith(specialtyBuyMode: mode);
  }

  /// Grants a starter Red weapon for the active Path during onboarding (idempotent).
  static CombatState grantTutorialStarterArtifact(CombatState state) {
    if (state.equippedArtifacts[ArtifactSlot.weapon] != null ||
        state.artifactBag.any((a) => a.id == 'tutorial_starter_weapon')) {
      return state;
    }
    final starter = ArtifactItem(
      id: 'tutorial_starter_weapon',
      setPath: state.activePath,
      slot: ArtifactSlot.weapon,
      rarity: ArtifactRarity.red,
      itemFloor: 1,
      enhanceLevel: 0,
      isLocked: false,
      mainStat: const ArtifactStatRoll(
        type: ArtifactStatType.flatStrike,
        value: 6.0,
      ),
      substats: const <ArtifactStatRoll>[
        ArtifactStatRoll(type: ArtifactStatType.strikePercent, value: 4.0),
      ],
    );
    return state.copyWith(
      artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[
        ...state.artifactBag,
        starter,
      ]),
    );
  }

  /// Marks onboarding tutorial as complete.
  static CombatState completeTutorial(CombatState state) {
    if (state.tutorialCompleted) return state;
    return state.copyWith(tutorialCompleted: true);
  }

  /// Toggles Auto-Advance vs. Farm Lock on regular floors.
  static CombatState toggleAutoAdvance(CombatState state) {
    return state.copyWith(autoAdvance: !state.autoAdvance);
  }

  /// Re-engages an unlocked Boss floor (`F % 10 == 0`) with a fresh boss trial.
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

  static Map<PathId, Map<ArtifactSlot, ArtifactItem?>> _withPathLoadout(
    CombatState state,
    PathId pathId,
    Map<ArtifactSlot, ArtifactItem?> loadout,
  ) {
    final next = Map<PathId, Map<ArtifactSlot, ArtifactItem?>>.of(
      state.equippedArtifactsByPath,
    );
    next[pathId] = Map<ArtifactSlot, ArtifactItem?>.unmodifiable(loadout);
    return Map<PathId, Map<ArtifactSlot, ArtifactItem?>>.unmodifiable(next);
  }

  static CombatState _applyAutoUpgrade(CombatState state) {
    if (!state.autoUpgradeArtifacts || state.inkDust.isZero) return state;

    final nextEquipped = Map<ArtifactSlot, ArtifactItem?>.of(
      state.equippedArtifacts,
    );
    var dust = state.inkDust;
    var upgradedAny = false;
    const maxSteps = 100; // 5 slots * 20 levels

    for (var step = 0; step < maxSteps; step++) {
      ArtifactSlot? bestSlot;
      ArtifactItem? bestItem;
      BigNum? bestCost;

      for (final slot in ArtifactSlot.values) {
        final item = nextEquipped[slot];
        if (item == null || item.enhanceLevel >= kMaxArtifactEnhanceLevel) {
          continue;
        }
        final cost = ArtifactEnhancer.enhanceCost(item);
        if (cost.isZero || dust < cost) continue;
        if (bestItem == null || item.enhanceLevel < bestItem.enhanceLevel) {
          bestSlot = slot;
          bestItem = item;
          bestCost = cost;
        }
      }

      if (bestSlot == null || bestItem == null || bestCost == null) break;
      dust = dust - bestCost;
      nextEquipped[bestSlot] = ArtifactEnhancer.enhance(bestItem);
      upgradedAny = true;
    }

    if (!upgradedAny) return state;
    return state.copyWith(
      inkDust: dust,
      equippedArtifactsByPath: _withPathLoadout(
        state,
        state.activePath,
        nextEquipped,
      ),
    );
  }

  static double _liveAps(
    CombatState state, {
    required double baseSummaryAps,
    required double bossElapsedAtTickStart,
  }) {
    var aps = baseSummaryAps;
    if (state.activePath == PathId.cook) {
      final perHit = _cookRampPerHit * (1 + state.activePathProgress.statLevel);
      final rampBonus = math.min(_cookRampCap, state.cookRampStacks * perHit);
      aps *= 1.0 + rampBonus;
    }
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
    return _deterministicRoll(tick, hit, floor) < chance;
  }

  static double _deterministicRoll(int tick, int hit, int floor) {
    var x = (tick * 0x9E3779B1) ^ (hit * 0x85EBCA6B) ^ (floor * 0xC2B2AE35);
    x = ((x ^ (x >> 16)) * 0x45D9F3B) & 0x7FFFFFFF;
    x = (x ^ (x >> 16)) & 0x7FFFFFFF;
    return x / 0x80000000;
  }
}
