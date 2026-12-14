import 'dart:math' as math;

import 'artifact.dart';
import 'bignum.dart';
import 'combat_state.dart';
import 'currencies.dart';
import 'floating_damage_number.dart';
import 'formulas.dart';
import 'gacha.dart';
import 'grand_trial.dart';
import 'path_catalog.dart';
import 'journal.dart';
import 'path_id.dart';
import 'scribe_profile.dart';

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
    if (!boss && state.isElite) maxHp = maxHp.scale(1.75);
    if (boss && state.equippedUltimates.contains(PathId.scribe)) {
      maxHp = maxHp.scale(_scribeBossHpFactor);
    }

    final bossLimit = state.statSummary.bossTimerSeconds;
    final initialCookStacks = resetFloorTimers
        ? (state.activePath == PathId.cook &&
                  state.activePathProgress.level >= 40
              ? 50
              : 0)
        : state.cookRampStacks;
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
      cookRampStacks: initialCookStacks,
      lastTriggeredUltimate:
          boss && state.equippedUltimates.contains(PathId.scribe)
          ? PathId.scribe
          : state.lastTriggeredUltimate,
      lastUltimateTick: boss && state.equippedUltimates.contains(PathId.scribe)
          ? state.tickCount
          : state.lastUltimateTick,
    );
  }

  /// Estimates sustained effective DPS combining Global Character Level, Gold
  /// upgrades, equipped artifacts, 2pc/4pc sets, shrines, Resonance, and
  /// active or mastered Cook Attack Cadence Ramp.
  static BigNum estimateEffectiveDps(CombatState state) {
    final summary = state.statSummary;
    if (!state.isCookRampEnabled || state.cookRampStacks <= 0) {
      return summary.effectiveDps;
    }
    final cookN = state.effectiveStatLevel(PathId.cook);
    final perHit = _cookRampPerHit * (1 + cookN);
    final cap =
        state.activePath == PathId.cook && state.activePathProgress.level >= 100
        ? 3.0
        : _cookRampCap;
    final rampBonus = math.min(cap, state.cookRampStacks * perHit);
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

  static const maxBurstCharge = 8;

  /// Shared by live play, training and the balance simulator.
  static ({CombatState state, int charge, bool milestone}) step(
    CombatState state,
    int charge, {
    double dtSeconds = .05,
    int? nowEpochMs,
    void Function(String source, BigNum damage)? recordDamage,
  }) {
    final result = tick(
      state,
      dtSeconds: dtSeconds,
      nowEpochMs: nowEpochMs,
      recordDamage: recordDamage,
    );
    var next = result.state;
    var milestone = result.didMilestone;
    if (next.hitCounter != state.hitCounter) {
      charge += result.didCrit ? 2 : 1;
    }
    if (charge >= maxBurstCharge && next.enemyDeathProgress <= 0) {
      final burst = tick(
        next.copyWith(attackAccumulator: 1),
        dtSeconds: .001,
        nowEpochMs: nowEpochMs,
        critRoll: (_) => true,
        recordDamage: recordDamage == null
            ? null
            : (_, v) => recordDamage('Ink Burst', v),
      );
      next = burst.state.copyWith(
        lastTriggeredUltimate: burst.state.activePath,
        lastUltimateTick: burst.state.tickCount,
        hitShakeIntensity: 1,
      );
      milestone = milestone || burst.didMilestone;
      charge = 0;
    }
    return (
      state: next,
      charge: charge.clamp(0, maxBurstCharge),
      milestone: milestone,
    );
  }

  /// Advances combat simulation by one fixed step (`dtSeconds` clamped to `[0, 0.25]`).
  static TickResult tick(
    CombatState state, {
    double dtSeconds = 0.05,
    int? nowEpochMs,
    bool Function(double chance)? critRoll,
    double Function()? dropRoll,
    void Function(String source, BigNum damage)? recordDamage,
  }) {
    final dt = dtSeconds.isFinite ? dtSeconds.clamp(0.0, _maxTickDt) : 0.0;
    if (dt <= 0.0) {
      return TickResult(state: state);
    }

    final nextTick = state.tickCount + 1;
    final epochMs = nowEpochMs ?? state.lastEpochMs;
    final ultimates = state.equippedUltimates;
    final summary = state.statSummary;

    final activeC = state.activePathProgress.constellationLevel;
    final constDpsMult = constellationDpsMultiplier(
      activeC,
      isMythic: state.activePath.isMythic,
    );
    var socketOverdrive = 1.0;
    for (final ultPath in ultimates) {
      final um = constellationUltimateMultiplier(
        state.paths[ultPath]?.constellationLevel ?? 0,
        isMythic: ultPath.isMythic,
      );
      if (um > 1.0) {
        socketOverdrive *= 1.0 + (um - 1.0) * 0.35;
      }
    }

    final scaledStrike =
        (summary.totalFlatStrike * summary.characterPowerMultiplier).scale(
          (1.0 + summary.strikePercentBonus) * constDpsMult * socketOverdrive,
        );
    final resonance = summary.globalResonance;
    final bossBonusFactor = state.isBossEncounter
        ? summary.bossDamageMult
        : 1.0;
    final critChance = summary.critChance;
    final critMult = summary.critMultiplier;
    final activeLevel = state.activePathProgress.level;
    final maxBossArmor = state.activePath == PathId.archer && activeLevel >= 100
        ? 0.30
        : 0.60;
    final effectiveArmor = state.isBossEncounter
        ? (bossArmorMitigation(state.currentFloor) - state.armorShred).clamp(
            0.0,
            maxBossArmor,
          )
        : 0.0;
    final armorFactor = 1.0 - effectiveArmor;
    final corrosionFactor = summary.corrosionDamageMult;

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
    var skillCooldownRemaining = math.max(
      0.0,
      state.skillCooldownRemaining - dt,
    );
    var ultimateTimerAccumulator = state.ultimateTimerAccumulator + dt;
    var summonAccumulator = state.summonAccumulator;
    var lastTriggeredUltimate = state.lastTriggeredUltimate;
    var lastUltimateTick = state.lastUltimateTick;
    var enemyCurrentHp = state.enemyCurrentHp;
    final enemyMaxHp = state.enemyMaxHp;
    var lastCritTick = state.lastCritTick;
    var nextDamageSeq = state.nextDamageSeq;
    var nextArtifactSeq = state.nextArtifactSeq;

    void markUltimateVfx(PathId ultPath) {
      lastTriggeredUltimate = ultPath;
      lastUltimateTick = nextTick;
    }

    if (state.isBossEncounter &&
        state.bossElapsedSeconds == 0.0 &&
        ultimates.contains(PathId.cook)) {
      markUltimateVfx(PathId.cook);
    } else if (state.isBossEncounter &&
        state.bossElapsedSeconds == 0.0 &&
        ultimates.contains(PathId.astronomer)) {
      markUltimateVfx(PathId.astronomer);
    }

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

    // 1. Direct attack strikes (with class-bound Lv.20/40/80/100 skills & global mastered attributes)
    while (attackAccumulator + _tickEpsilon >= 1.0 && !enemyCurrentHp.isZero) {
      attackAccumulator = math.max(0.0, attackAccumulator - 1.0);
      hitCounter += 1;

      final isFlurry =
          ultimates.contains(PathId.rogue) &&
          (hitCounter % _rogueFlurryInterval == 0);
      final effectiveCritChance =
          (state.activePath == PathId.rogue &&
              activeLevel >= 40 &&
              enemyCurrentHp > enemyMaxHp.scale(0.70))
          ? (critChance + 0.05).clamp(0.0, 1.0)
          : critChance;
      final isCrit =
          isFlurry ||
          (critRoll != null
              ? critRoll(effectiveCritChance)
              : _defaultCritRoll(
                  effectiveCritChance,
                  nextTick,
                  hitCounter,
                  state.currentFloor,
                ));

      final isSuperCrit =
          isCrit &&
          summary.superCritChance > 0.0 &&
          _deterministicRoll(nextTick + 7, hitCounter, state.currentFloor) <
              summary.superCritChance;

      var hitSkillMult = 1.0;
      if (state.activePath == PathId.warrior) {
        if (activeLevel >= 20 && hitCounter % 4 == 0) hitSkillMult *= 2.5;
        if (activeLevel >= 100 && enemyCurrentHp < enemyMaxHp.scale(0.50)) {
          hitSkillMult *= 1.35;
        }
      } else if (state.activePath == PathId.rogue) {
        if (activeLevel >= 20 && hitCounter % 3 == 0) hitSkillMult *= 1.2;
        if (activeLevel >= 100 && hitCounter % 10 == 0) hitSkillMult *= 2.0;
      } else if (state.activePath == PathId.scribe) {
        if (activeLevel >= 100 &&
            state.isBossEncounter &&
            bossTimerRemaining <= 10.0) {
          hitSkillMult *= 1.25;
        }
      } else if (state.activePath == PathId.cook) {
        if (activeLevel >= 20) {
          hitSkillMult *= 1.0 + math.min(0.30, cookRampStacks * 0.015);
        }
        if (activeLevel >= 80 && cookRampStacks >= 84) hitSkillMult *= 1.20;
      } else if (state.activePath == PathId.blacksmith) {
        if (activeLevel >= 20 && hitCounter % 5 == 0) hitSkillMult *= 2.2;
      } else if (state.activePath == PathId.archer) {
        if (activeLevel >= 20 && hitCounter % 4 == 0) hitSkillMult *= 2.8;
      } else if (state.activePath == PathId.merchant) {
        if (activeLevel >= 20 && hitCounter % 5 == 0) hitSkillMult *= 2.5;
      }

      if (state.activePath == PathId.warrior && activeLevel >= 80 && isCrit) {
        skillCooldownRemaining = math.max(0.0, skillCooldownRemaining - 1.0);
      } else if (state.activePath == PathId.monk &&
          activeLevel >= 40 &&
          hitCounter % 6 == 0) {
        skillCooldownRemaining = math.max(0.0, skillCooldownRemaining - 1.0);
      }

      var critFactor = 1.0;
      if (isFlurry) {
        critFactor = critMult * _rogueFlurryCritMult;
        markUltimateVfx(PathId.rogue);
      } else if (isSuperCrit) {
        critFactor = critMult * (ultimates.contains(PathId.archer) ? 2.0 : 1.5);
        if (ultimates.contains(PathId.archer)) {
          markUltimateVfx(PathId.archer);
        }
      } else if (isCrit) {
        critFactor = critMult;
      }

      // Echo Strikes (Monk active/mastered Specialty + Monk Ultimate Thousand Palms)
      var echoMultiplier = 1.0;
      final effectiveEchoChance =
          (summary.echoStrikeChance +
                  (state.activePath == PathId.monk &&
                          activeLevel >= 80 &&
                          isCrit
                      ? 0.10
                      : 0.0))
              .clamp(0.0, 0.95);
      if (effectiveEchoChance > 0.0 &&
          _deterministicRoll(nextTick + 13, hitCounter, state.currentFloor) <
              effectiveEchoChance) {
        echoMultiplier +=
            (state.activePath == PathId.monk && activeLevel >= 100)
            ? 1.15
            : 1.0;
      }
      if (ultimates.contains(PathId.monk) && hitCounter % 10 == 0) {
        echoMultiplier += 3.0;
        markUltimateVfx(PathId.monk);
      }

      final damage = (scaledStrike * resonance).scale(
        critFactor *
            hitSkillMult *
            echoMultiplier *
            armorFactor *
            bossBonusFactor *
            corrosionFactor,
      );
      recordDamage?.call(isCrit ? 'Critical' : 'Strikes', damage);
      enemyCurrentHp = enemyCurrentHp - damage;

      if (isCrit) {
        didCrit = true;
        lastCritTick = nextTick;
        hitShake = 1.0;
        addFloatingDamage('${damage.formatCompact()}!', isCrit: true);
        appendLog(
          LogTag.crit,
          '${isFlurry ? 'FLURRY CRIT' : (isSuperCrit ? 'SUPER CRIT' : 'CRIT')} '
          '${damage.formatCompact()}',
        );
      } else {
        hitShake = math.max(hitShake, 0.45);
        addFloatingDamage(damage.formatCompact());
        final attackName = kPathCatalog[state.activePath]!.basicAttackName;
        appendLog(LogTag.hit, '$attackName ${damage.formatCompact()}');
      }

      if (state.isCookRampEnabled && cookRampStacks < _maxCookRampStacks) {
        cookRampStacks += 1;
      }

      if (state.activePath == PathId.mage ||
          ultimates.contains(PathId.mage) ||
          (state.activePath == PathId.alchemist && activeLevel >= 40)) {
        dotActive = true;
      }

      if (!enemyCurrentHp.isZero &&
          ultimates.contains(PathId.warrior) &&
          enemyCurrentHp < enemyMaxHp.scale(_warriorExecuteThreshold)) {
        enemyCurrentHp = BigNum.zero;
        markUltimateVfx(PathId.warrior);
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

    // 1b. Class-Bound Lv. 60 Burst Skill (and Astronomer Lv. 20 Starlight Pulse)
    if (!enemyKilled &&
        !enemyCurrentHp.isZero &&
        skillCooldownRemaining <= _tickEpsilon &&
        (activeLevel >= 60 ||
            (state.activePath == PathId.astronomer && activeLevel >= 20))) {
      final burst = _classBurstSkill(state.activePath, activeLevel);
      if (burst != null) {
        final ultBoost = ultimates.contains(PathId.astronomer) ? 1.25 : 1.0;
        final astroMasteryBoost =
            state.activePath == PathId.astronomer && activeLevel >= 100
            ? 1.40
            : 1.0;
        final burstArmorFactor = burst.ignoreHalfArmor
            ? 1.0 - (effectiveArmor * 0.5)
            : armorFactor;
        final burstCrit = burst.guaranteedCrit ? critMult : 1.0;
        final burstBossDouble = burst.doubleOnBoss && state.isBossEncounter
            ? 2.0
            : 1.0;
        final burstDamage = (scaledStrike * resonance).scale(
          burst.multiplier *
              burstCrit *
              burstBossDouble *
              ultBoost *
              astroMasteryBoost *
              burstArmorFactor *
              bossBonusFactor *
              corrosionFactor,
        );
        recordDamage?.call('Skills', burstDamage);
        enemyCurrentHp = enemyCurrentHp - burstDamage;
        skillCooldownRemaining =
            burst.cooldownSeconds * summary.skillCooldownMult;
        hitShake = math.max(hitShake, 0.85);
        addFloatingDamage(
          '${burstDamage.formatCompact()}!',
          isCrit: burst.guaranteedCrit,
        );
        appendLog(LogTag.hit, '${burst.name} ${burstDamage.formatCompact()}');
        if (burst.guaranteedCrit) {
          didCrit = true;
          lastCritTick = nextTick;
        }
        if (enemyCurrentHp.isZero) {
          enemyKilled = true;
        }
      }
    }

    // 1c. Periodic Alchemist Ultimate (Volatile Catalyst every 10s) & Puppeteer Cranes
    if (!enemyKilled && !enemyCurrentHp.isZero) {
      if (ultimates.contains(PathId.alchemist) &&
          ultimateTimerAccumulator >= 10.0) {
        ultimateTimerAccumulator -= 10.0;
        final blast = (scaledStrike * resonance).scale(
          8.0 * bossBonusFactor * corrosionFactor,
        );
        recordDamage?.call('Skills', blast);
        enemyCurrentHp = enemyCurrentHp - blast;
        markUltimateVfx(PathId.alchemist);
        addFloatingDamage('${blast.formatCompact()}!', isDot: true);
        appendLog(LogTag.dot, 'Volatile Catalyst ${blast.formatCompact()}');
        if (enemyCurrentHp.isZero) {
          enemyKilled = true;
        }
      }

      var craneStrikeFactor = 0.0;
      if (state.activePath == PathId.puppeteer && activeLevel >= 20) {
        craneStrikeFactor += activeLevel >= 100 ? 0.875 : 0.35;
      }
      if (ultimates.contains(PathId.puppeteer)) {
        craneStrikeFactor += 0.80;
      }
      if (!enemyKilled && craneStrikeFactor > 0.0) {
        final craneRate =
            1.0 + 0.20 * state.effectiveStatLevel(PathId.puppeteer);
        summonAccumulator += dt * craneRate;
        while (summonAccumulator + _tickEpsilon >= 1.0 &&
            !enemyCurrentHp.isZero) {
          summonAccumulator = math.max(0.0, summonAccumulator - 1.0);
          final craneCrit =
              (state.activePath == PathId.puppeteer && activeLevel >= 40)
              ? (1.0 - critChance + critChance * critMult)
              : 1.0;
          final craneDmg = (scaledStrike * resonance).scale(
            craneStrikeFactor *
                craneCrit *
                armorFactor *
                bossBonusFactor *
                corrosionFactor,
          );
          recordDamage?.call('Summons', craneDmg);
          enemyCurrentHp = enemyCurrentHp - craneDmg;
          if (ultimates.contains(PathId.puppeteer)) {
            markUltimateVfx(PathId.puppeteer);
          }
          addFloatingDamage(craneDmg.formatCompact());
          if (enemyCurrentHp.isZero) {
            enemyKilled = true;
            break;
          }
        }
      }
    }

    // 2. Continuous DoT ticks (bypasses Boss Armor; Mage Specialty is 100% global when mastered)
    final hasDotSource =
        state.activePath == PathId.mage ||
        ultimates.contains(PathId.mage) ||
        (state.activePath == PathId.alchemist && activeLevel >= 40);
    if (!enemyKilled && dotActive && hasDotSource) {
      var dotTickRate = 1.0 + 0.15 * state.effectiveStatLevel(PathId.mage);
      if (state.activePath == PathId.mage &&
          activeLevel >= 100 &&
          state.isBossEncounter) {
        dotTickRate *= 1.5;
      }
      dotAccumulator += dt * dotTickRate;

      while (dotAccumulator + _tickEpsilon >= 1.0 && !enemyCurrentHp.isZero) {
        dotAccumulator = math.max(0.0, dotAccumulator - 1.0);
        var baseRatio = state.activePath == PathId.mage
            ? 1.0
            : (state.activePath == PathId.alchemist && activeLevel >= 40
                  ? 0.15
                  : _mageNonMageBurnRatio);
        if (state.activePath == PathId.mage) {
          if (activeLevel >= 20) baseRatio *= 1.25;
          if (activeLevel >= 40) {
            baseRatio *= 1.0 + math.min(0.75, 0.15 * floorCombatSeconds);
          }
          if (activeLevel >= 80) baseRatio *= 1.25;
        }
        final dotRamp = ultimates.contains(PathId.mage)
            ? (1.0 + _mageDotRampPerSec * floorCombatSeconds)
            : 1.0;
        if (ultimates.contains(PathId.mage)) {
          markUltimateVfx(PathId.mage);
        }
        final dotDamage = (scaledStrike * resonance).scale(
          baseRatio * dotRamp * bossBonusFactor * corrosionFactor,
        );
        recordDamage?.call('Status', dotDamage);
        enemyCurrentHp = enemyCurrentHp - dotDamage;
        addFloatingDamage(dotDamage.formatCompact(), isDot: true);
        appendLog(LogTag.dot, 'Ink Burn ${dotDamage.formatCompact()}');

        if (!enemyCurrentHp.isZero &&
            ultimates.contains(PathId.warrior) &&
            enemyCurrentHp < enemyMaxHp.scale(_warriorExecuteThreshold)) {
          enemyCurrentHp = BigNum.zero;
          markUltimateVfx(PathId.warrior);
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
      skillCooldownRemaining: skillCooldownRemaining,
      ultimateTimerAccumulator: ultimateTimerAccumulator,
      summonAccumulator: summonAccumulator,
      lastTriggeredUltimate: lastTriggeredUltimate,
      lastUltimateTick: lastUltimateTick,
      tickCount: nextTick,
      lastCritTick: lastCritTick,
      combatLog: List<CombatLogEntry>.unmodifiable(log),
      floatingDamages: List<FloatingDamageNumber>.unmodifiable(damages),
      defeatedBoss: state.defeatedBoss && deathProgress > 0,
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
        activePathLevel: activeLevel,
      );
      final updatedMaterials = Map<String, BigNum>.of(state.materials);
      updatedMaterials[activePath.materialId] =
          (updatedMaterials[activePath.materialId] ?? BigNum.zero) + matDrop;

      final earnedGold = goldDrop(
        killedFloor,
        isBoss: wasBoss,
        goldMultiplier: summary.goldMultiplier,
      );
      var updatedGold =
          state.gold +
          earnedGold.scale(
            state.isRareElite
                ? 8
                : state.isElite
                ? 3
                : 1,
          );
      var updatedDust = state.inkDust;
      var updatedSeals = state.bossSeals;
      var updatedReforge = state.reforgeStones;
      var updatedOracleInk = state.oracleInk + (wasBoss ? 10 : 1);
      var updatedRelicShards = state.relicShards;

      if (wasBoss) {
        updatedSeals += bossSealDrop(killedFloor);
        if (killedFloor >= 100 || killedFloor % 20 == 0) {
          updatedReforge +=
              1 +
              (killedFloor >= kExponentialScalingFloor
                  ? (killedFloor - 50) ~/ 30
                  : 0);
        }
      }

      // Deterministic artifact drop check (multi-drop scaling at Floor 51+)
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
        final dropCount = ArtifactEnhancer.dropQuantityForFloor(
          killedFloor,
          isBoss: wasBoss,
        );
        for (var d = 0; d < dropCount; d++) {
          final seq = nextArtifactSeq++;
          final seed =
              (killedFloor * 0x9E3779B1) ^
              (seq * 0x85EBCA6B) ^
              (nextTick * 0xC2B2AE35) ^
              (d * 0x27D4EB2D);
          final rolled = ArtifactGenerator.rollFromFloor(
            floor: killedFloor,
            setPath: activePath,
            random: math.Random(seed),
            id: 'art_${epochMs}_$seq',
          );
          droppedArtifact ??= rolled;
          updatedRelicShards += rolled.rarity.tierIndex + 1;

          final autoSalvage =
              state.autoSalvageRarity >= 0 &&
              rolled.rarity.tierIndex < state.autoSalvageRarity;
          final classBagCount = updatedBag
              .where((a) => a.setPath == activePath)
              .length;
          if (autoSalvage || classBagCount >= kMaxArtifactBagCapacity) {
            final reward = ArtifactEnhancer.salvageReward(
              rolled,
              yieldMultiplier: summary.salvageYieldMultiplier,
            );
            updatedDust = updatedDust + reward.dust;
            updatedReforge += reward.reforgeStones;
            updatedRelicShards += 2 * (rolled.rarity.tierIndex + 1);
          } else {
            updatedBag.add(rolled);
          }
        }
      }

      final expDrop = mobExpDrop(killedFloor, isBoss: wasBoss);

      // Track 1: Uncapped Global Character Level (always gains EXP on every kill)
      var updatedCharLevel = state.characterLevel;
      var updatedCharExp = state.characterExp + expDrop;
      while (true) {
        final req = characterExpRequired(updatedCharLevel);
        if (updatedCharExp >= req) {
          updatedCharExp = updatedCharExp - req;
          updatedCharLevel++;
          didLevelUp = true;
        } else {
          break;
        }
      }

      // Track 2: Per-Class Mastery (Lv. 1..100, unlocks Skills every 20 levels)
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
        currentFloor = killedFloor + 1;
        floorKills = 0;
        highestFloor = math.max(highestFloor, currentFloor);
        resetFloorTimers = true;
      } else {
        final nextKills = floorKills + 1;
        appendLog(
          LogTag.kill,
          'F$killedFloor ($nextKills/$kKillsPerFloor) '
          '+${matDrop.formatCompact()} ${activePath.materialName}',
        );
        if (nextKills >= kKillsPerFloor) {
          if (state.autoAdvance) {
            currentFloor = killedFloor + 1;
            floorKills = 0;
            highestFloor = math.max(highestFloor, currentFloor);
            resetFloorTimers = true;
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
        characterLevel: updatedCharLevel,
        characterExp: updatedCharExp,
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
        materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
        gold: updatedGold,
        inkDust: updatedDust,
        bossSeals: updatedSeals,
        reforgeStones: updatedReforge,
        oracleInk: updatedOracleInk,
        relicShards: updatedRelicShards,
        artifactBag: List<ArtifactItem>.unmodifiable(updatedBag),
        nextArtifactSeq: nextArtifactSeq,
        defeatedBoss: wasBoss,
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

    // Dynamic Ink Bleed tension & Over-Resonance burst window
    final targetTension = ((summary.attackSpeed / 6.0) + (didCrit ? 0.25 : 0.0))
        .clamp(0.0, 1.0);
    final nextTension =
        state.inkTension +
        (targetTension - state.inkTension) * math.min(1.0, dt * 3.5);
    var nextOverRes = math.max(0.0, state.overResonanceRemaining - dt);
    final ultJustTriggered = nextState.lastUltimateTick == nextTick;
    if (ultJustTriggered ||
        (didCrit && nextState.cookRampStacks >= 25 && nextTick % 40 == 0)) {
      nextOverRes = 2.0;
    }

    nextState = nextState.copyWith(
      inkTension: nextTension,
      overResonanceRemaining: nextOverRes,
    );
    if (nextState.activeGrandTrial != null) {
      final trialStep = _advanceGrandTrialInBackground(
        nextState,
        dt: dt,
        nowEpochMs: epochMs,
      );
      nextState = trialStep.state;
      didMilestone = didMilestone || trialStep.didMilestone;
    }
    final before = state.journal;
    final journal = nextState.journal.advance(
      epochMs,
      kill: enemyKilled,
      crit: didCrit,
      elite: enemyKilled && state.isElite,
      boss: enemyKilled && state.isBossEncounter,
      path: enemyKilled ? state.activePath : null,
    );
    if (!identical(journal, nextState.journal)) {
      final earned =
          journal.completed -
          (before.day == journal.day ? before.completed : 0);
      nextState = nextState.copyWith(
        journal: journal,
        oracleInk: nextState.oracleInk + earned * 10,
      );
      if (earned > 0 ||
          journal.eliteReward != before.eliteReward ||
          journal.bossReward != before.bossReward) {
        didMilestone = true;
      }
    }
    nextState = evaluateScribeMilestones(nextState, nowEpochMs: epochMs);

    return TickResult(
      state: nextState,
      didCrit: didCrit,
      didMilestone: didMilestone,
      didLevelUp: didLevelUp,
      droppedArtifact: droppedArtifact,
    );
  }

  /// Switches the active Path freely with zero currency cost or progress loss.
  ///
  /// Locked Myth Classes cannot be equipped until summoned via the Mythic Altar.
  static CombatState switchPath(CombatState state, PathId targetPath) {
    if (state.activePath == targetPath) return state;
    final progress = state.paths[targetPath];
    if (progress != null && !progress.isUnlocked) return state;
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

  /// Compares one affordable level at a time, including existing set bonuses.
  static BaseStatType? bestDamageUpgrade(CombatState state) {
    BaseStatType? best;
    var efficiency = BigNum.zero;
    final current = state.statSummary.effectiveDps;
    for (final stat in BaseStatType.values) {
      final upgraded = upgradeBaseStat(state, stat);
      if (identical(upgraded, state)) continue;
      final projected = upgraded.statSummary.effectiveDps;
      if (projected <= current) continue;
      final gain =
          (projected - current) /
          stat.costForLevel(state.baseStatLevels[stat] ?? 0);
      if (gain > efficiency) {
        best = stat;
        efficiency = gain;
      }
    }
    return best;
  }

  static double nextBossSeconds(CombatState state) => estimateBossKillSeconds(
    floor: state.currentFloor + 1,
    baseDps: state.statSummary.effectiveDps,
    equippedUltimates: state.equippedUltimates,
    armorShred: state.armorShred,
  );

  static bool canRetryNextBoss(CombatState state) =>
      !state.autoAdvance &&
      isBossFloor(state.currentFloor + 1) &&
      state.highestFloor > state.currentFloor;

  static CombatState retryIfReady(CombatState state) {
    if (!canRetryNextBoss(state) ||
        state.isInGrandTrial ||
        nextBossSeconds(state) > state.statSummary.bossTimerSeconds) {
      return state;
    }
    return retryBoss(state);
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

  /// Save equipment references and socket order for this Path.
  static CombatState saveBuild(CombatState state, String name) {
    if (!buildNames.contains(name)) return state;
    final preset = BuildPreset({
      for (final e in state.equippedArtifacts.entries)
        if (e.value != null) e.key: e.value!.id,
    }, state.sockets);
    return state.copyWith(
      journal: state.journal.settings(
        builds: {
          ...state.journal.builds,
          '${state.activePath.id}:$name': preset,
        },
      ),
    );
  }

  /// Validate the entire swap before applying it, including the final bag size.
  static CombatState? restoreBuild(CombatState state, String name) {
    final preset = state.journal.builds['${state.activePath.id}:$name'];
    if (preset == null) return null;
    final pool = [
      ...state.artifactBag,
      for (final item
          in state.equippedArtifacts.values.whereType<ArtifactItem>())
        item.copyWith(clearEquippedSlot: true),
    ];
    final gear = <ArtifactSlot, ArtifactItem?>{...kEmptyArtifactLoadout};
    for (final e in preset.items.entries) {
      final index = pool.indexWhere(
        (item) =>
            item.id == e.value &&
            item.setPath == state.activePath &&
            item.slot == e.key,
      );
      if (index < 0) return null;
      gear[e.key] = pool.removeAt(index).copyWith(equippedSlot: e.key);
    }
    if (pool.where((a) => a.setPath == state.activePath).length >
        kMaxArtifactBagCapacity) {
      return null;
    }
    var next = state.copyWith(
      artifactBag: List.unmodifiable(pool),
      equippedArtifactsByPath: _withPathLoadout(state, state.activePath, gear),
      sockets: List<PathId?>.filled(state.sockets.length, null),
    );
    for (final (i, p) in preset.sockets.indexed) {
      if (p == null) continue;
      next = equipSocket(next, i, p);
      if (next.sockets[i] != p) return null;
    }
    return next;
  }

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
    if (item == null) {
      return state;
    }
    final classBagCount = state.artifactBag
        .where((a) => a.setPath == item.setPath)
        .length;
    if (classBagCount >= kMaxArtifactBagCapacity) {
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

  /// Enhances an equipped or bagged artifact by `+1` (up to its rarity cap) using Ink Dust.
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
      relicShards: state.relicShards + 2 * (item.rarity.tierIndex + 1),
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
    var shards = state.relicShards;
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
        shards += 2 * (item.rarity.tierIndex + 1);
      }
    }
    if (!salvagedAny) return state;

    final updated = state.copyWith(
      inkDust: dust,
      reforgeStones: stones,
      relicShards: shards,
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
    if (!isSocketUnlocked(
      socketIndex,
      state.masteredCount,
      bonusSockets: state.bonusSocketCount,
    )) {
      return state;
    }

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
    const maxSteps = 5 * kMaxArtifactEnhanceLevel; // 5 slots * Rainbow cap

    for (var step = 0; step < maxSteps; step++) {
      ArtifactSlot? bestSlot;
      ArtifactItem? bestItem;
      BigNum? bestCost;

      for (final slot in ArtifactSlot.values) {
        final item = nextEquipped[slot];
        if (item == null || item.isMaxEnhanced) {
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

  /// Live cooldown info for timed socketed Ultimates, or `null` for passive Ultimates.
  static ({double totalSeconds, double remainingSeconds})? socketCooldownInfo(
    CombatState state,
    PathId ultimatePath,
  ) {
    if (ultimatePath == PathId.alchemist) {
      final rem = (10.0 - state.ultimateTimerAccumulator).clamp(0.0, 10.0);
      return (totalSeconds: 10.0, remainingSeconds: rem);
    }
    if (ultimatePath == PathId.cook && state.isBossEncounter) {
      final rem = (12.0 - state.bossElapsedSeconds).clamp(0.0, 12.0);
      if (rem > 0.0) {
        return (totalSeconds: 12.0, remainingSeconds: rem);
      }
    }
    return null;
  }

  /// Public live cooldown info for the active Path's burst skill, if unlocked.
  static ({String name, double totalCooldownSeconds, double remainingSeconds})?
  activeBurstSkillInfo(CombatState state) {
    final burst = _classBurstSkill(
      state.activePath,
      state.activePathProgress.level,
    );
    if (burst == null) return null;
    final totalCd = burst.cooldownSeconds * state.statSummary.skillCooldownMult;
    return (
      name: burst.name,
      totalCooldownSeconds: totalCd,
      remainingSeconds: state.skillCooldownRemaining.clamp(0.0, totalCd),
    );
  }

  static ({
    String name,
    double cooldownSeconds,
    double multiplier,
    bool ignoreHalfArmor,
    bool guaranteedCrit,
    bool doubleOnBoss,
  })?
  _classBurstSkill(PathId path, int level) {
    if (path == PathId.astronomer && level >= 20 && level < 60) {
      return (
        name: 'Starlight Pulse',
        cooldownSeconds: 5.0,
        multiplier: 3.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      );
    }
    if (level < 60) return null;
    return switch (path) {
      PathId.warrior => (
        name: 'Bloodline Rend',
        cooldownSeconds: 8.0,
        multiplier: 6.0,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.mage => (
        name: 'Ink Vortex',
        cooldownSeconds: 9.0,
        multiplier: 5.0,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.rogue => (
        name: 'Shadow Step',
        cooldownSeconds: 7.0,
        multiplier: 3.5,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.scribe => (
        name: 'Sealed Verdict',
        cooldownSeconds: 10.0,
        multiplier: 5.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.cook => (
        name: 'Cleaver Chop',
        cooldownSeconds: 6.0,
        multiplier: 4.8,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.blacksmith => (
        name: 'Molten Quench',
        cooldownSeconds: 10.0,
        multiplier: 4.5,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.archer => (
        name: 'Rain of Quills',
        cooldownSeconds: 8.0,
        multiplier: 7.5,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.monk => (
        name: 'Cinnabar Bell',
        cooldownSeconds: 9.0,
        multiplier: 4.5,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.alchemist => (
        name: 'Flask Shatter',
        cooldownSeconds: 8.0,
        multiplier: 3.5,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.puppeteer => (
        name: 'Origami Swarm',
        cooldownSeconds: 10.0,
        multiplier: 6.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.merchant => (
        name: 'Abacus Strike',
        cooldownSeconds: 9.0,
        multiplier: 4.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.astronomer => (
        name: 'Comet Fall',
        cooldownSeconds: 12.0,
        multiplier: 8.0,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.musashi => (
        name: 'Five Rings Slash',
        cooldownSeconds: 7.0,
        multiplier: 6.5,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.arthur => (
        name: 'Pendragon Surge',
        cooldownSeconds: 8.0,
        multiplier: 7.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.sunWukong => (
        name: 'Havoc in Heaven',
        cooldownSeconds: 6.0,
        multiplier: 6.0,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.joan => (
        name: 'Sacred Charge',
        cooldownSeconds: 7.0,
        multiplier: 5.5,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.nezha => (
        name: 'Samadhi Lotus Spear',
        cooldownSeconds: 6.0,
        multiplier: 8.0,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.gilgamesh => (
        name: 'Enuma Elish',
        cooldownSeconds: 9.0,
        multiplier: 9.5,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.susanoo => (
        name: 'Eight-Fold Tempest',
        cooldownSeconds: 7.0,
        multiplier: 8.5,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.anubis => (
        name: 'Verdict of the Scales',
        cooldownSeconds: 8.0,
        multiplier: 8.0,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.athena => (
        name: 'Nike’s Lance',
        cooldownSeconds: 7.0,
        multiplier: 7.5,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.cuChulainn => (
        name: 'Soaring Spear of Barbed Death',
        cooldownSeconds: 7.0,
        multiplier: 9.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.tesla => (
        name: 'Death Ray Discharge',
        cooldownSeconds: 7.0,
        multiplier: 8.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.daVinci => (
        name: 'Ornithopter Barrage',
        cooldownSeconds: 8.0,
        multiplier: 7.5,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: false,
      ),
      PathId.simoHayha => (
        name: '505th Round',
        cooldownSeconds: 8.0,
        multiplier: 10.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.bruceLee => (
        name: 'One-Inch Shockwave',
        cooldownSeconds: 5.5,
        multiplier: 7.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.huaMulan => (
        name: 'Magnolia Crescent',
        cooldownSeconds: 6.5,
        multiplier: 7.5,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.genghisKhan => (
        name: 'Sky-Darkening Volley',
        cooldownSeconds: 7.0,
        multiplier: 8.5,
        ignoreHalfArmor: false,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.mahoraga => (
        name: 'Adapted Dismantle',
        cooldownSeconds: 6.5,
        multiplier: 9.5,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.sukuna => (
        name: 'World-Cutting Slash',
        cooldownSeconds: 7.0,
        multiplier: 11.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.gojo => (
        name: 'Hollow Technique: Purple',
        cooldownSeconds: 8.0,
        multiplier: 12.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
      PathId.nanami => (
        name: 'Ratio: Black Flash',
        cooldownSeconds: 6.5,
        multiplier: 9.0,
        ignoreHalfArmor: true,
        guaranteedCrit: true,
        doubleOnBoss: false,
      ),
      PathId.frieren => (
        name: 'Zoltraak Barrage',
        cooldownSeconds: 7.0,
        multiplier: 10.0,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.stark => (
        name: 'Lightning Strike Cleave',
        cooldownSeconds: 7.0,
        multiplier: 10.5,
        ignoreHalfArmor: true,
        guaranteedCrit: false,
        doubleOnBoss: true,
      ),
      PathId.himmel => (
        name: 'Ten-Year Journey Slash',
        cooldownSeconds: 6.0,
        multiplier: 9.0,
        ignoreHalfArmor: false,
        guaranteedCrit: true,
        doubleOnBoss: true,
      ),
    };
  }

  /// Claims startup 1,000-pull milestone [milestoneIndex] (0..4 → Floors 10..50),
  /// awarding 200 Mythic Altar pulls (`20,000` Oracle Ink).
  static CombatState claimPullMilestone(CombatState state, int milestoneIndex) {
    if (!state.canClaimPullMilestone(milestoneIndex)) return state;
    return state.copyWith(
      oracleInk: state.oracleInk + kStartupOracleInkPerMilestone,
      claimedPullMilestonesMask:
          state.claimedPullMilestonesMask | (1 << milestoneIndex),
    );
  }

  /// Executes `1x` or `10x` pulls on the Mythic Altar (Class Banner).
  static ({CombatState state, GachaPullBatchResult? result}) pullMythBanner(
    CombatState state,
    int count, {
    math.Random? random,
  }) {
    final safeCount = count == 10 ? 10 : 1;
    final cost = safeCount == 10 ? kMythTenPullCost : kMythPullCost;
    if (state.oracleInk < cost) {
      return (state: state, result: null);
    }

    final banner =
        state.gachaBanners[GachaBannerId.mythClass] ??
        const GachaBannerState(bannerId: GachaBannerId.mythClass);
    final rng =
        random ??
        math.Random(
          state.lastEpochMs ^
              (banner.totalPulls * 0x9E3779B1) ^
              state.tickCount,
        );
    final batch = GachaEngine.rollMythBanner(
      count: safeCount,
      bannerState: banner,
      unlockedPaths: <PathId, bool>{
        for (final entry in state.paths.entries)
          entry.key: entry.value.isUnlocked,
      },
      constellations: <PathId, int>{
        for (final entry in state.paths.entries)
          entry.key: entry.value.constellationLevel,
      },
      highestFloor: state.highestFloor,
      random: rng,
      nextArtifactSeq: state.nextArtifactSeq,
    );

    final nextPaths = Map<PathId, PathProgressState>.of(state.paths);
    var nextInk = state.oracleInk - cost;
    var nextGold = state.gold;
    var nextDust = state.inkDust;
    var nextSeals = state.bossSeals;
    var nextStones = state.reforgeStones;

    for (final entry in batch.entries) {
      if (entry.pathId != null) {
        final pid = entry.pathId!;
        final existing =
            nextPaths[pid] ??
            PathProgressState(
              pathId: pid,
              level: 1,
              exp: BigNum.zero,
              statLevel: 0,
              isMastered: false,
            );
        nextPaths[pid] = existing.copyWith(
          isUnlocked: true,
          constellationLevel: entry.newConstellationLevel,
        );
        nextInk += entry.overflowRefundInk;
        nextStones += entry.overflowRefundReforgeStones;
      } else {
        nextGold = nextGold + entry.bonusGold;
        nextDust = nextDust + entry.bonusInkDust;
        nextSeals += entry.bonusBossSeals;
        nextStones += entry.bonusReforgeStones;
      }
    }

    final nextBanners = Map<GachaBannerId, GachaBannerState>.of(
      state.gachaBanners,
    )..[GachaBannerId.mythClass] = batch.updatedBannerState;

    final updated = state.copyWith(
      oracleInk: nextInk,
      gold: nextGold,
      inkDust: nextDust,
      bossSeals: nextSeals,
      reforgeStones: nextStones,
      paths: Map<PathId, PathProgressState>.unmodifiable(nextPaths),
      gachaBanners: Map<GachaBannerId, GachaBannerState>.unmodifiable(
        nextBanners,
      ),
    );
    return (state: updated, result: batch);
  }

  /// Executes `1x` or `10x` pulls on the Standard Scroll (Standard Paths only).
  static ({CombatState state, GachaPullBatchResult? result}) pullStandardBanner(
    CombatState state,
    int count, {
    math.Random? random,
  }) {
    final safeCount = count == 10 ? 10 : 1;
    final cost = safeCount == 10 ? kStandardTenPullCost : kStandardPullCost;
    if (state.oracleInk < cost) {
      return (state: state, result: null);
    }

    final banner =
        state.gachaBanners[GachaBannerId.standardClass] ??
        const GachaBannerState(bannerId: GachaBannerId.standardClass);
    final rng =
        random ??
        math.Random(
          state.lastEpochMs ^
              (banner.totalPulls * 0x517CC1B7) ^
              state.tickCount,
        );
    final batch = GachaEngine.rollStandardBanner(
      count: safeCount,
      bannerState: banner,
      constellations: <PathId, int>{
        for (final entry in state.paths.entries)
          entry.key: entry.value.constellationLevel,
      },
      highestFloor: state.highestFloor,
      random: rng,
      nextArtifactSeq: state.nextArtifactSeq,
    );

    final nextPaths = Map<PathId, PathProgressState>.of(state.paths);
    var nextInk = state.oracleInk - cost;
    var nextGold = state.gold;
    var nextDust = state.inkDust;
    var nextStones = state.reforgeStones;

    for (final entry in batch.entries) {
      if (entry.pathId != null) {
        final pid = entry.pathId!;
        final existing =
            nextPaths[pid] ??
            PathProgressState(
              pathId: pid,
              level: 1,
              exp: BigNum.zero,
              statLevel: 0,
              isMastered: false,
            );
        nextPaths[pid] = existing.copyWith(
          isUnlocked: true,
          constellationLevel: entry.newConstellationLevel,
        );
        nextInk += entry.overflowRefundInk;
        nextStones += entry.overflowRefundReforgeStones;
      } else {
        nextGold = nextGold + entry.bonusGold;
        nextDust = nextDust + entry.bonusInkDust;
        nextStones += entry.bonusReforgeStones;
      }
    }

    final nextBanners = Map<GachaBannerId, GachaBannerState>.of(
      state.gachaBanners,
    )..[GachaBannerId.standardClass] = batch.updatedBannerState;

    final updated = evaluateScribeMilestones(
      state.copyWith(
        oracleInk: nextInk,
        gold: nextGold,
        inkDust: nextDust,
        reforgeStones: nextStones,
        paths: Map<PathId, PathProgressState>.unmodifiable(nextPaths),
        gachaBanners: Map<GachaBannerId, GachaBannerState>.unmodifiable(
          nextBanners,
        ),
      ),
    );
    return (state: updated, result: batch);
  }

  /// Executes `1x` or `10x` pulls on the Relic Forge (Artifact Banner).
  static ({CombatState state, GachaPullBatchResult? result}) pullArtifactBanner(
    CombatState state,
    int count, {
    math.Random? random,
  }) {
    final safeCount = count == 10 ? 10 : 1;
    final cost = safeCount == 10 ? kArtifactTenPullCost : kArtifactPullCost;
    if (state.relicShards < cost) {
      return (state: state, result: null);
    }

    final banner =
        state.gachaBanners[GachaBannerId.artifactSummon] ??
        const GachaBannerState(bannerId: GachaBannerId.artifactSummon);
    final rng =
        random ??
        math.Random(
          state.lastEpochMs ^
              (banner.totalPulls * 0x85EBCA6B) ^
              state.nextArtifactSeq,
        );
    final batch = GachaEngine.rollArtifactBanner(
      count: safeCount,
      bannerState: banner,
      activePath: state.activePath,
      highestFloor: state.highestFloor,
      startArtifactSeq: state.nextArtifactSeq,
      random: rng,
    );

    final nextBag = List<ArtifactItem>.of(state.artifactBag);
    var nextDust = state.inkDust;
    var nextStones = state.reforgeStones;
    var nextShards = state.relicShards - cost;

    for (final entry in batch.entries) {
      final item = entry.artifact;
      if (item == null) continue;
      final classBagCount = nextBag
          .where((a) => a.setPath == item.setPath)
          .length;
      if (classBagCount >= kMaxArtifactBagCapacity) {
        final reward = ArtifactEnhancer.salvageReward(
          item,
          yieldMultiplier: state.statSummary.salvageYieldMultiplier,
        );
        nextDust = nextDust + reward.dust;
        nextStones += reward.reforgeStones;
        nextShards += 2 * (item.rarity.tierIndex + 1);
      } else {
        nextBag.add(item);
      }
    }

    final nextBanners = Map<GachaBannerId, GachaBannerState>.of(
      state.gachaBanners,
    )..[GachaBannerId.artifactSummon] = batch.updatedBannerState;

    final updated = state.copyWith(
      relicShards: nextShards,
      inkDust: nextDust,
      reforgeStones: nextStones,
      artifactBag: List<ArtifactItem>.unmodifiable(nextBag),
      nextArtifactSeq: batch.nextArtifactSeq,
      gachaBanners: Map<GachaBannerId, GachaBannerState>.unmodifiable(
        nextBanners,
      ),
    );
    return (state: updated, result: batch);
  }

  /// Begins a permanent, zero-gate 60-second infinite-HP Grand Trial DPS check.
  static CombatState startGrandTrial(CombatState state, GrandTrialId trialId) {
    final log = List<CombatLogEntry>.of(state.combatLog)
      ..add(
        CombatLogEntry(
          tick: state.tickCount,
          tag: LogTag.mastery,
          message:
              'Grand Trial begun in background: ${trialId.displayName} (60s Monolith)',
        ),
      );
    if (log.length > 50) log.removeRange(0, log.length - 50);
    return state.copyWith(
      activeGrandTrial: ActiveGrandTrialState.start(trialId),
      clearLastGrandTrialResult: true,
      combatLog: List<CombatLogEntry>.unmodifiable(log),
    );
  }

  /// Abandons an active Grand Trial early while still granting rewards based on damage dealt.
  static CombatState abandonGrandTrial(CombatState state, {int? nowEpochMs}) {
    if (state.activeGrandTrial == null) return state;
    final settled = _settleGrandTrial(
      state,
      nowEpochMs: nowEpochMs ?? state.lastEpochMs,
      wasAbandoned: true,
    );
    return settled.state;
  }

  /// Clears the last completed Grand Trial reward summary modal/banner.
  static CombatState dismissGrandTrialResult(CombatState state) {
    if (state.lastGrandTrialResult == null) return state;
    return state.copyWith(clearLastGrandTrialResult: true);
  }

  /// Updates the local Scribe Profile username, active title, or Hanko radical.
  static CombatState updateScribeProfile(
    CombatState state, {
    String? username,
    String? activeTitle,
    String? hankoRadical,
  }) {
    final current = state.scribeProfile;
    final nextUsername = username != null
        ? sanitizeScribeUsername(username)
        : current.username;
    final nextHanko = hankoRadical != null
        ? sanitizeHankoRadical(hankoRadical)
        : current.hankoRadical;
    var nextTitle = current.activeTitle;
    if (activeTitle != null) {
      final isUnlocked = current.titles.values.any(
        (t) => t.displayTitle == activeTitle && t.isUnlocked,
      );
      if (isUnlocked) {
        nextTitle = activeTitle;
      }
    }
    return state.copyWith(
      scribeProfile: current.copyWith(
        username: nextUsername,
        activeTitle: nextTitle,
        hankoRadical: nextHanko,
      ),
    );
  }

  /// Updates Peak DPS and auto-unlocks any newly earned offline Scribe Titles.
  static CombatState evaluateScribeMilestones(
    CombatState state, {
    int? nowEpochMs,
  }) {
    final profile = state.scribeProfile;
    final currentDps = estimateEffectiveDps(state);
    final nextPeak = currentDps > profile.peakDps
        ? currentDps
        : profile.peakDps;

    final hasMythic = state.paths.entries.any(
      (e) => e.key.isMythic && e.value.isUnlocked,
    );
    final hasC6 = state.paths.values.any(
      (p) => p.constellationLevel >= kMaxConstellationLevel,
    );
    final ashTier =
        state.grandTrials[GrandTrialId.slateOfAsh]?.highestTierCleared ?? 0;
    final golemTier =
        state.grandTrials[GrandTrialId.carvedGolem]?.highestTierCleared ?? 0;
    final pageTier =
        state.grandTrials[GrandTrialId.flutteringPage]?.highestTierCleared ?? 0;
    final vortexTier =
        state.grandTrials[GrandTrialId.inkwellVortex]?.highestTierCleared ?? 0;

    final checks = <String, bool>{
      'title_spotless': true,
      'title_floor_50': state.highestFloor >= 50,
      'title_floor_80': state.highestFloor >= 80,
      'title_floor_100': state.highestFloor >= 100,
      'title_floor_200': state.highestFloor >= 200,
      'title_master_1': state.masteredCount >= 1,
      'title_master_6': state.masteredCount >= 6,
      'title_master_12': state.masteredCount >= 12,
      'title_mythic': hasMythic,
      'title_c6': hasC6,
      'title_trial_ash': ashTier >= 1,
      'title_trial_golem': golemTier >= 1,
      'title_trial_page': pageTier >= 1,
      'title_trial_vortex': vortexTier >= 1,
      'title_trial_master':
          ashTier >= 5 && golemTier >= 5 && pageTier >= 5 && vortexTier >= 5,
    };

    var titlesChanged = false;
    final updatedTitles = Map<String, ScribeTitleState>.of(profile.titles);
    final nowDt = DateTime.fromMillisecondsSinceEpoch(
      nowEpochMs ?? state.lastEpochMs,
      isUtc: true,
    );

    for (final spec in kScribeTitleCatalog) {
      final existing = updatedTitles[spec.titleKey];
      final shouldUnlock = checks[spec.titleKey] ?? false;
      if (existing == null) {
        updatedTitles[spec.titleKey] = ScribeTitleState(
          titleKey: spec.titleKey,
          displayTitle: spec.displayTitle,
          isUnlocked: shouldUnlock,
          unlockedAt: shouldUnlock ? nowDt : null,
        );
        titlesChanged = true;
      } else if (!existing.isUnlocked && shouldUnlock) {
        updatedTitles[spec.titleKey] = existing.copyWith(
          isUnlocked: true,
          unlockedAt: nowDt,
        );
        titlesChanged = true;
      }
    }

    if (!titlesChanged && nextPeak == profile.peakDps) {
      return state;
    }

    return state.copyWith(
      scribeProfile: profile.copyWith(
        peakDps: nextPeak,
        titles: Map<String, ScribeTitleState>.unmodifiable(updatedTitles),
      ),
    );
  }

  /// Settles an active Grand Trial (completed or abandoned) and grants all damage-scaled rewards.
  static ({CombatState state, bool didMilestone}) _settleGrandTrial(
    CombatState state, {
    required int nowEpochMs,
    required bool wasAbandoned,
  }) {
    final active = state.activeGrandTrial!;
    final trial = active.trialId;
    final summary = state.statSummary;
    final existingRecord =
        state.grandTrials[trial] ?? GrandTrialRecordState(trialId: trial);
    final result = computeGrandTrialRewards(
      trialId: trial,
      totalDamage: active.totalDamageDealt,
      previousHighestTier: existingRecord.highestTierCleared,
      previousBestDamage: existingRecord.bestDamage,
      highestFloor: state.highestFloor,
      materialMultiplier: summary.materialMultiplier,
      goldMultiplier: summary.goldMultiplier,
      elapsedSeconds: wasAbandoned
          ? active.elapsedSeconds
          : kGrandTrialDurationSeconds,
      wasAbandoned: wasAbandoned,
    );

    final updatedMaterials = Map<String, BigNum>.of(state.materials);
    updatedMaterials[state.activePath.materialId] =
        (updatedMaterials[state.activePath.materialId] ?? BigNum.zero) +
        result.gainedMaterials;

    final updatedTrials = Map<GrandTrialId, GrandTrialRecordState>.of(
      state.grandTrials,
    );
    final nowDt = DateTime.fromMillisecondsSinceEpoch(nowEpochMs, isUtc: true);
    updatedTrials[trial] = existingRecord.copyWith(
      highestTierCleared: math.max(
        existingRecord.highestTierCleared,
        result.tierReached,
      ),
      bestDamage: result.newPersonalBest
          ? result.totalDamage
          : existingRecord.bestDamage,
      firstClearedAt:
          existingRecord.firstClearedAt ??
          (result.tierReached >= 1 ? nowDt : null),
    );

    final statusVerb = wasAbandoned ? 'settled' : 'complete';
    final log = List<CombatLogEntry>.of(state.combatLog)
      ..add(
        CombatLogEntry(
          tick: state.tickCount,
          tag: LogTag.mastery,
          message:
              '${trial.displayName} $statusVerb: ${result.totalDamage.formatCompact()} dmg '
              '(Tier ${result.tierReached}) · +${result.gainedMaterials.formatCompact()} mat',
        ),
      );
    if (log.length > 50) log.removeRange(0, log.length - 50);

    final journal = state.journal.advance(
      nowEpochMs,
      victory: !wasAbandoned && result.tierReached >= 1 ? trial : null,
    );
    final weekly = journal.weekWon > state.journal.weekWon;
    var finished = state.copyWith(
      journal: journal,
      lastEpochMs: nowEpochMs,
      clearActiveGrandTrial: true,
      lastGrandTrialResult: result,
      grandTrials: Map<GrandTrialId, GrandTrialRecordState>.unmodifiable(
        updatedTrials,
      ),
      materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
      gold: state.gold + result.gainedGold,
      inkDust: state.inkDust + result.gainedInkDust,
      reforgeStones: state.reforgeStones + result.gainedReforgeStones,
      oracleInk: state.oracleInk + result.gainedOracleInk,
      relicShards:
          state.relicShards + result.gainedRelicShards + (weekly ? 25 : 0),
      bossSeals: state.bossSeals + result.gainedBossSeals,
      combatLog: List<CombatLogEntry>.unmodifiable(log),
    );
    finished = evaluateScribeMilestones(finished, nowEpochMs: nowEpochMs);
    return (
      state: finished,
      didMilestone:
          weekly || result.newlyClearedTiers > 0 || result.newPersonalBest,
    );
  }

  /// Advances an active 60-second Grand Trial in the background alongside floor combat.
  static ({CombatState state, bool didMilestone})
  _advanceGrandTrialInBackground(
    CombatState state, {
    required double dt,
    required int nowEpochMs,
  }) {
    final active = state.activeGrandTrial!;
    final trial = active.trialId;
    final summary = state.statSummary;
    final ultimates = state.equippedUltimates;

    final elapsed = math.min(
      kGrandTrialDurationSeconds,
      active.elapsedSeconds + dt,
    );
    final remaining = math.max(0.0, kGrandTrialDurationSeconds - elapsed);

    final activeC = state.activePathProgress.constellationLevel;
    final constDpsMult = constellationDpsMultiplier(
      activeC,
      isMythic: state.activePath.isMythic,
    );
    var socketOverdrive = 1.0;
    for (final ultPath in ultimates) {
      final um = constellationUltimateMultiplier(
        state.paths[ultPath]?.constellationLevel ?? 0,
        isMythic: ultPath.isMythic,
      );
      if (um > 1.0) {
        socketOverdrive *= 1.0 + (um - 1.0) * 0.35;
      }
    }

    final trialDoctrineMult =
        1.0 + state.scribeProfile.doctrine.trialDamageBonus;
    final synergyMult = trial == GrandTrialId.inkwellVortex
        ? (1.0 + 0.15 * state.masteredCount + 0.20 * ultimates.length)
        : 1.0;
    final scaledStrike =
        (summary.totalFlatStrike * summary.characterPowerMultiplier).scale(
          (1.0 + summary.strikePercentBonus) *
              constDpsMult *
              socketOverdrive *
              summary.bossDamageMult *
              trialDoctrineMult *
              synergyMult,
        );
    final resonance = summary.globalResonance;

    // Trial-specific defensive modifiers
    final barrierActive = trial.isBarrierActiveAt(elapsed);
    final barrierFactor = trial.hasAlternatingBarrier
        ? (barrierActive ? 0.10 : 2.25)
        : 1.0;
    final effectiveArmor = (trial.armorMitigation - state.armorShred).clamp(
      0.0,
      0.85,
    );
    final armorFactor = 1.0 - effectiveArmor;
    final directFactor =
        trial.directDamageMult *
        armorFactor *
        barrierFactor *
        summary.corrosionDamageMult;
    final dotFactor = trial.dotImmune
        ? 0.0
        : trial.dotDamageMult *
              armorFactor *
              barrierFactor *
              summary.corrosionDamageMult;

    final liveAps = _liveAps(
      state,
      baseSummaryAps: summary.attackSpeed,
      bossElapsedAtTickStart: active.elapsedSeconds,
    );

    final superCritMult = ultimates.contains(PathId.archer)
        ? summary.critMultiplier * 2.0
        : summary.critMultiplier * 1.5;
    final normalCritEv =
        (1.0 - summary.critChance) +
        summary.critChance *
            ((1.0 - summary.superCritChance) * summary.critMultiplier +
                summary.superCritChance * superCritMult);
    final critEv = ultimates.contains(PathId.rogue)
        ? (4.0 * normalCritEv + 4.0 * summary.critMultiplier) / 5.0
        : normalCritEv;

    var tickDamage = (scaledStrike * resonance).scale(
      liveAps * dt * critEv * directFactor,
    );

    // Status / DoT background contribution
    if (dotFactor > 0.0) {
      final mageN = state.effectiveStatLevel(PathId.mage);
      final alchN = state.effectiveStatLevel(PathId.alchemist);
      final hasDotSource =
          state.activePath == PathId.mage ||
          state.activePath == PathId.alchemist ||
          ultimates.contains(PathId.mage) ||
          ultimates.contains(PathId.alchemist);
      if (hasDotSource) {
        final dotMult =
            (1.0 + 0.30 * mageN + 0.18 * alchN) *
            constellationSkillMultiplier(
              activeC,
              isMythic: state.activePath.isMythic,
            );
        tickDamage =
            tickDamage +
            (scaledStrike * resonance).scale(1.4 * dotMult * dotFactor * dt);
      }
    }

    final totalDamage = active.totalDamageDealt + tickDamage;
    final updatedState = state.copyWith(
      activeGrandTrial: active.copyWith(
        elapsedSeconds: elapsed,
        timeRemaining: remaining,
        totalDamageDealt: totalDamage,
      ),
    );

    if (remaining <= _tickEpsilon) {
      return _settleGrandTrial(
        updatedState,
        nowEpochMs: nowEpochMs,
        wasAbandoned: false,
      );
    }
    return (state: updatedState, didMilestone: false);
  }

  static double _liveAps(
    CombatState state, {
    required double baseSummaryAps,
    required double bossElapsedAtTickStart,
  }) {
    var aps = baseSummaryAps;
    if (state.isCookRampEnabled) {
      final cookN = state.effectiveStatLevel(PathId.cook);
      final perHit = _cookRampPerHit * (1 + cookN);
      final cap =
          state.activePath == PathId.cook &&
              state.activePathProgress.level >= 100
          ? 3.0
          : _cookRampCap;
      final rampBonus = math.min(cap, state.cookRampStacks * perHit);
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
