import 'dart:ui' show AppLifecycleState;

import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/combat_engine.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/currencies.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/path_catalog.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

CombatState _masterPath(
  CombatState state,
  PathId path, {
  int statLevel = 0,
  int masteredAt = 1764681600000,
}) {
  final updated = Map<PathId, PathProgressState>.of(state.paths);
  updated[path] = updated[path]!.copyWith(
    level: kMaxPathLevel,
    exp: BigNum.zero,
    statLevel: statLevel,
    isMastered: true,
    masteredAtEpochMs: masteredAt,
  );
  return state.copyWith(
    paths: Map<PathId, PathProgressState>.unmodifiable(updated),
  );
}

CombatState _withStatLevel(CombatState state, PathId path, int statLevel) {
  final updated = Map<PathId, PathProgressState>.of(state.paths);
  updated[path] = updated[path]!.copyWith(statLevel: statLevel);
  return state.copyWith(
    paths: Map<PathId, PathProgressState>.unmodifiable(updated),
  );
}

CombatState _withMaterial(CombatState state, PathId path, BigNum amount) {
  final updated = Map<String, BigNum>.of(state.materials);
  updated[path.materialId] = amount;
  return state.copyWith(materials: Map<String, BigNum>.unmodifiable(updated));
}

CombatState _runTicks(
  CombatState start,
  int ticks, {
  double dtSeconds = 0.05,
  bool Function(double chance)? critRoll,
}) {
  var current = start;
  for (var i = 0; i < ticks; i++) {
    current = CombatEngine.tick(
      current,
      dtSeconds: dtSeconds,
      nowEpochMs: current.lastEpochMs + (dtSeconds * 1000).round(),
      critRoll: critRoll,
    ).state;
  }
  return current;
}

void main() {
  test('queued retry waits for enough damage and consumes the queue once', () {
    final farm = CombatState.initial().copyWith(
      currentFloor: 9,
      highestFloor: 10,
      autoAdvance: false,
    );
    expect(CombatEngine.retryIfReady(farm), same(farm));
    final ready = farm.copyWith(baseStatLevels: {BaseStatType.strike: 10000});
    final next = CombatEngine.retryIfReady(ready);
    expect(next.currentFloor, 10);
    expect(
      GameUiState(
        isLoaded: true,
        combat: ready,
        retryWhenReady: true,
      ).copyWith(combat: next).retryWhenReady,
      isFalse,
    );
  });
  test('damage suggestion respects available gold', () {
    final state = CombatState.initial().copyWith(gold: BigNum.zero);
    expect(CombatEngine.bestDamageUpgrade(state), isNull);
    expect(
      CombatEngine.bestDamageUpgrade(state.copyWith(gold: BigNum.fromInt(10))),
      BaseStatType.strike,
    );
  });
  const baseEpoch = 1764681600000;

  group('PathCatalog & CombatState', () {
    test('catalog defines all 6 launch Paths with non-empty specs', () {
      expect(kPathCatalog.length, PathId.values.length);
      for (final path in PathId.values) {
        final spec = kPathCatalog[path]!;
        expect(spec.pathId, path);
        expect(spec.statName, isNotEmpty);
        expect(spec.basicAttackName, isNotEmpty);
        expect(spec.ultimateName, isNotEmpty);
        expect(spec.ultimateDescription, isNotEmpty);
        expect(spec.brushDescription, isNotEmpty);
      }
    });

    test('initial state starts at Floor 1 Warrior with clean collections', () {
      final s = CombatState.initial(nowEpochMs: baseEpoch);
      expect(s.currentFloor, 1);
      expect(s.highestFloor, 1);
      expect(s.floorKills, 0);
      expect(s.autoAdvance, isTrue);
      expect(s.activePath, PathId.warrior);
      expect(s.paths.length, PathId.values.length);
      expect(s.materials.length, PathId.values.length);
      expect(s.sockets.length, PathId.values.length);
      expect(s.strokes.length, PathId.values.length);
      expect(s.masteredCount, 0);
      expect(s.visibleMasteredStrokes, isEmpty);
      expect(s.enemyMaxHp, mobHealth(1));
      expect(s.enemyCurrentHp, mobHealth(1));
      expect(s.isBossEncounter, isFalse);
    });

    test('dtSeconds clamps to 0.25s and combat log caps at 40 entries', () {
      var s = CombatState.initial(nowEpochMs: baseEpoch);
      // Giant dt clamped to 0.25s: at 1.0 APS, 0.25s produces 0 hits yet.
      final clamped = CombatEngine.tick(
        s,
        dtSeconds: 10.0,
        critRoll: (_) => false,
      );
      expect(clamped.state.floorCombatSeconds, closeTo(0.25, 1e-9));
      expect(clamped.state.hitCounter, 0);

      // Non-positive dt is a strict no-op.
      final noop = CombatEngine.tick(s, dtSeconds: 0.0);
      expect(noop.state.tickCount, 0);

      // Generate > 50 hits and verify combatLog never exceeds 40 entries.
      s = _runTicks(s, 1200, critRoll: (_) => false);
      expect(s.combatLog.length, lessThanOrEqualTo(kMaxCombatLogEntries));
      expect(s.combatLog.length, kMaxCombatLogEntries);
    });
  });

  group('Floor Loop: 10-Kill Advance, Farm Lock, Boss 30s Trial', () {
    test('10 kills advances floor when autoAdvance is true', () {
      // Give Warrior high statLevel to one-shot Floor 1 mobs on every hit.
      var s = _withStatLevel(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        60,
      );
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

      // 1.0 APS -> 20 ticks per hit. 10 kills = 200 ticks.
      s = _runTicks(s, 200, critRoll: (_) => false);

      expect(s.currentFloor, 2);
      expect(s.highestFloor, 2);
      expect(s.floorKills, 0);
      expect(s.enemyMaxHp, mobHealth(2));
      expect(s.activeMaterialAmount >= BigNum.fromInt(10), isTrue);
    });

    test('Farm Lock stays on floor F and resets kills at 10', () {
      var s = _withStatLevel(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        60,
      );
      s = CombatEngine.toggleAutoAdvance(s);
      expect(s.autoAdvance, isFalse);

      // 15 seconds -> 15 kills on Floor 1: floor stays 1, floorKills == 5.
      s = _runTicks(s, 300, critRoll: (_) => false);

      expect(s.currentFloor, 1);
      expect(s.highestFloor, 1);
      expect(s.floorKills, 5);
      expect(s.activeMaterialAmount >= BigNum.fromInt(15), isTrue);
    });

    test('Boss victory within 30s awards 5x drops and advances to F + 1', () {
      var s = _withStatLevel(
        CombatState.initial(nowEpochMs: baseEpoch)
            .copyWith(currentFloor: 10, highestFloor: 10),
        PathId.warrior,
        200, // huge strike -> fast kill
      );
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);
      expect(s.isBossEncounter, isTrue);
      expect(s.enemyMaxHp, bossHealth(10));
      expect(s.bossTimerRemaining, closeTo(30.0, 1e-9));

      s = _runTicks(s, 40, critRoll: (_) => false); // 2 seconds

      expect(s.currentFloor, 11);
      expect(s.highestFloor, 11);
      expect(s.isBossEncounter, isFalse);
      expect(
        s.activeMaterialAmount >= floorMaterialDrop(10, isBoss: true),
        isTrue,
      );
      expect(s.combatLog.any((e) => e.tag == LogTag.boss), isTrue);
    });

    test(
      'Boss 30s timeout falls back to F - 1, enables Farm Lock, and logs [!]',
      () {
        // Floor 10 boss HP is ~65,924; Warrior N=0 deals 15 DPS -> guaranteed timeout.
        var s = CombatState.initial(nowEpochMs: baseEpoch)
            .copyWith(currentFloor: 10, highestFloor: 10);
        s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

        // 30.0s = 600 ticks at 50ms.
        s = _runTicks(s, 600, critRoll: (_) => false);

        expect(s.currentFloor, 9);
        expect(s.highestFloor, 10);
        expect(s.autoAdvance, isFalse);
        expect(s.floorKills, 0);
        expect(s.isBossEncounter, isFalse);
        expect(
          s.combatLog.any(
            (e) => e.tag == LogTag.warning && e.message.contains('[!]'),
          ),
          isTrue,
        );

        // Retry Boss re-enters Floor 10 with fresh 30.0s timer and autoAdvance ON.
        final retried = CombatEngine.retryBoss(s);
        expect(retried.currentFloor, 10);
        expect(retried.isBossEncounter, isTrue);
        expect(retried.autoAdvance, isTrue);
        expect(retried.bossTimerRemaining, closeTo(30.0, 1e-9));
        expect(retried.enemyCurrentHp, bossHealth(10));
      },
    );

    test('retryBoss is a no-op if next boss floor was never unlocked', () {
      final s = CombatState.initial(nowEpochMs: baseEpoch)
          .copyWith(currentFloor: 9, highestFloor: 9);
      final after = CombatEngine.retryBoss(s);
      expect(after.currentFloor, 9);
      expect(after.isBossEncounter, isFalse);
    });

    test('milestone flag fires on Lv. 100 mastery', () {
      var s = _withStatLevel(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        500,
      );
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

      // Reaching Lv. 100 triggers didMilestone & mastery log.
      final almostMasteredPaths = Map<PathId, PathProgressState>.of(s.paths);
      almostMasteredPaths[PathId.warrior] = almostMasteredPaths[PathId.warrior]!
          .copyWith(
            level: 99,
            exp: pathExpRequired(99) - BigNum.one,
            isMastered: false,
          );
      var mState = s.copyWith(
        currentFloor: 50,
        highestFloor: 100,
        floorKills: 0,
        paths: Map<PathId, PathProgressState>.unmodifiable(almostMasteredPaths),
      );
      mState = CombatEngine.spawnEnemyForFloor(mState, resetFloorTimers: true);

      var sawMasteryMilestone = false;
      var sawLevelUp = false;
      for (var i = 0; i < 40; i++) {
        final res = CombatEngine.tick(mState, critRoll: (_) => false);
        mState = res.state;
        if (res.didMilestone) sawMasteryMilestone = true;
        if (res.didLevelUp) sawLevelUp = true;
        if (mState.activePathProgress.isMastered) break;
      }
      expect(sawMasteryMilestone, isTrue);
      expect(sawLevelUp, isTrue);
      expect(mState.activePathProgress.level, kMaxPathLevel);
      expect(mState.activePathProgress.exp, BigNum.zero);
      expect(mState.activePathProgress.isMastered, isTrue);
      expect(mState.activePathProgress.masteredAtEpochMs, isNotNull);
      expect(mState.combatLog.any((e) => e.tag == LogTag.mastery), isTrue);
    });
  });

  group('All 6 Launch Paths (Active Profiles)', () {
    test(
      'Warrior: Flat Physical Strike scales exponentially with statLevel N',
      () {
        final base = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          enemyMaxHp: BigNum.fromInt(10000),
          enemyCurrentHp: BigNum.fromInt(10000),
        );
        final upgraded = _withStatLevel(base, PathId.warrior, 20);

        final baseAfterHit = _runTicks(base, 20, critRoll: (_) => false);
        final upAfterHit = _runTicks(upgraded, 20, critRoll: (_) => false);

        final baseDmg = base.enemyMaxHp - baseAfterHit.enemyCurrentHp;
        final upDmg = upgraded.enemyMaxHp - upAfterHit.enemyCurrentHp;

        expect(baseDmg.toDouble(), closeTo(kBaseStrike, 1e-6));
        expect(upDmg > baseDmg.scale(10.0), isTrue);
        expect(
          CombatEngine.estimateEffectiveDps(upgraded) >
              CombatEngine.estimateEffectiveDps(base),
          isTrue,
        );
      },
    );

    test(
      'Mage: Ink Burn DoT frequency scales with N and bypasses Boss Armor',
      () {
        // Floor 200 Boss has 20% armor mitigation.
        var mageLow = CombatEngine.switchPath(
          CombatState.initial(nowEpochMs: baseEpoch)
              .copyWith(currentFloor: 200, highestFloor: 200),
          PathId.mage,
        );
        mageLow = CombatEngine.spawnEnemyForFloor(
          mageLow,
          resetFloorTimers: true,
        );
        final mageHigh = _withStatLevel(
          mageLow,
          PathId.mage,
          20,
        ); // +3.0 ticks/s -> 4.0 ticks/s

        // Run 5 seconds (100 ticks) with no crits.
        final resLow = _runTicks(mageLow, 100, critRoll: (_) => false);
        final resHigh = _runTicks(mageHigh, 100, critRoll: (_) => false);

        final dotLogsLow = resLow.combatLog
            .where((e) => e.tag == LogTag.dot)
            .length;
        final dotLogsHigh = resHigh.combatLog
            .where((e) => e.tag == LogTag.dot)
            .length;
        expect(dotLogsLow, greaterThan(0));
        expect(dotLogsHigh, greaterThan(dotLogsLow));

        // Verify DoT tick damage bypasses Floor 200's 20% boss armor:
        // Direct hit on F200 boss deals 15 * 0.8 = 12; DoT tick deals full 15.
        final singleHitDotState = mageLow.copyWith(
          enemyMaxHp: BigNum.fromInt(10000),
          enemyCurrentHp: BigNum.fromInt(10000),
          dotActive: true,
          dotAccumulator: 0.96,
          attackAccumulator: 0.0,
        );
        final hpBefore = singleHitDotState.enemyCurrentHp;
        final afterDot = CombatEngine.tick(
          singleHitDotState,
          critRoll: (_) => false,
        ).state;
        final dotDamage = (hpBefore - afterDot.enemyCurrentHp).toDouble();
        expect(dotDamage, closeTo(kBaseStrike, 1e-6));
      },
    );

    test('Rogue: 1.4x base APS and +0.15x crit multiplier per N', () {
      var warrior = CombatState.initial(nowEpochMs: baseEpoch)
          .copyWith(currentFloor: 20, highestFloor: 20);
      warrior = CombatEngine.spawnEnemyForFloor(
        warrior,
        resetFloorTimers: true,
      );

      var rogue = CombatEngine.switchPath(warrior, PathId.rogue);
      rogue = _withStatLevel(
        rogue,
        PathId.rogue,
        10,
      ); // critMult = 2.0 + 1.5 = 3.5x

      // Over 10s (200 ticks): Warrior lands 10 hits; Rogue lands 14 hits.
      final wEnd = _runTicks(warrior, 200, critRoll: (_) => false);
      final rEnd = _runTicks(rogue, 200, critRoll: (_) => false);
      expect(wEnd.hitCounter, 10);
      expect(rEnd.hitCounter, 14);

      // Guaranteed crit via critRoll deals 15 * 3.5 = 52.5 on a regular floor.
      final regRogue = _withStatLevel(
        CombatEngine.switchPath(
          CombatState.initial(nowEpochMs: baseEpoch)
              .copyWith(currentFloor: 5, highestFloor: 5),
          PathId.rogue,
        ),
        PathId.rogue,
        10,
      );
      final spawned = CombatEngine.spawnEnemyForFloor(
        regRogue,
        resetFloorTimers: true,
      );
      final hpBefore = spawned.enemyCurrentHp;
      // 1.4 APS -> first hit lands within 15 ticks (0.75s * 1.4 = 1.05).
      final afterCrit = _runTicks(spawned, 15, critRoll: (_) => true);
      final dmg = (hpBefore - afterCrit.enemyCurrentHp).toDouble();
      expect(dmg, closeTo(kBaseStrike * 4.5, 1e-5));
    });

    test('Scribe: shreds boss armor by -1.5% per N down to 0%', () {
      // Floor 300 Boss has 30% armor (0.05 * 6 = 0.30).
      var baseBoss = CombatState.initial(nowEpochMs: baseEpoch)
          .copyWith(currentFloor: 300, highestFloor: 300);
      baseBoss =
          CombatEngine.spawnEnemyForFloor(
            baseBoss,
            resetFloorTimers: true,
          ).copyWith(
            enemyMaxHp: BigNum.fromInt(10000),
            enemyCurrentHp: BigNum.fromInt(10000),
          );

      final scribe0 = CombatEngine.switchPath(baseBoss, PathId.scribe);
      final scribe20 = _withStatLevel(
        scribe0,
        PathId.scribe,
        20,
      ); // -30% armor -> 0%

      expect(scribe0.armorShred, closeTo(0.0, 1e-9));
      expect(scribe20.armorShred, closeTo(0.30, 1e-9));

      // Single non-crit strike at 1.0s (20 ticks):
      // Scribe N=0 deals 15 * 0.70 = 10.5; Scribe N=20 deals full 15.0.
      final after0 = _runTicks(scribe0, 20, critRoll: (_) => false);
      final after20 = _runTicks(scribe20, 20, critRoll: (_) => false);
      final dmg0 = (scribe0.enemyMaxHp - after0.enemyCurrentHp).toDouble();
      final dmg20 = (scribe20.enemyMaxHp - after20.enemyCurrentHp).toDouble();
      expect(dmg0, closeTo(10.5, 1e-5));
      expect(dmg20, closeTo(15.0, 1e-5));
    });

    test('Cook: rhythm strikes ramp APS per hit up to +200% cap', () {
      var cook = CombatEngine.switchPath(
        CombatState.initial(nowEpochMs: baseEpoch)
            .copyWith(currentFloor: 20, highestFloor: 20),
        PathId.cook,
      );
      cook = _withStatLevel(
        cook,
        PathId.cook,
        10,
      ); // +13.2% per hit -> caps in ~16 hits
      cook = CombatEngine.spawnEnemyForFloor(cook, resetFloorTimers: true);

      // Run 10 seconds (200 ticks) on Floor 20 boss.
      final after = _runTicks(cook, 200, critRoll: (_) => false);
      // Without ramp, 10s at 1.0 APS = 10 hits. With ramp up to 3.0 APS, significantly > 10.
      expect(after.hitCounter, greaterThan(15));
      expect(after.cookRampStacks, greaterThan(10));

      // Verify cap at +200% (3.0x APS) even at max stacks:
      final maxed = cook.copyWith(cookRampStacks: 200, hitCounter: 0);
      final after10sMaxed = _runTicks(maxed, 200, critRoll: (_) => false);
      expect(after10sMaxed.hitCounter, 30); // 10s * 3.0 APS = 30 hits
    });

    test('Blacksmith: scales material drops (+4% per N) and cracks minor boss armor', () {
      var bs = CombatEngine.switchPath(
        CombatState.initial(nowEpochMs: baseEpoch)
            .copyWith(currentFloor: 100, highestFloor: 100),
        PathId.blacksmith,
      );
      bs = _withStatLevel(
        bs,
        PathId.blacksmith,
        25,
      ); // +200% material drops -> 3.0x
      expect(bs.materialMultiplier, closeTo(3.0, 1e-9));
      expect(bs.armorShred, closeTo(0.05, 1e-9));

      // Floor 100 boss has 10% armor -> Blacksmith cracks 5% -> deals 15 * 0.95 = 14.25.
      final spawned =
          CombatEngine.spawnEnemyForFloor(bs, resetFloorTimers: true).copyWith(
            enemyMaxHp: BigNum.fromInt(10000),
            enemyCurrentHp: BigNum.fromInt(10000),
          );
      final afterHit = _runTicks(spawned, 20, critRoll: (_) => false);
      final dmg = (spawned.enemyMaxHp - afterHit.enemyCurrentHp).toDouble();
      expect(dmg, closeTo(14.25, 1e-5));
    });
  });

  group('All 6 Mastered Ultimates', () {
    test(
      "Warrior Ultimate (Executioner's Weight): executes target below 18% HP",
      () {
        var s = _masterPath(
          CombatState.initial(nowEpochMs: baseEpoch)
              .copyWith(currentFloor: 10, highestFloor: 100),
          PathId.warrior,
        );
        s = CombatEngine.equipSocket(s, 0, PathId.warrior);
        s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

        // Give boss huge HP and place at 18.0001% HP so one hit drops it below 18% without one-shotting!
        final hugeMax = BigNum.normalize(1.0, 15);
        final justAbove = hugeMax.scale(0.18) + BigNum.fromInt(5);
        s = s.copyWith(enemyMaxHp: hugeMax, enemyCurrentHp: justAbove);

        final after = _runTicks(s, 20, critRoll: (_) => false);
        expect(after.currentFloor, 11); // boss slain immediately
        expect(after.combatLog.any((e) => e.tag == LogTag.exec), isTrue);
      },
    );

    test('Mage Ultimate (Cataclysmic Resonance): ramps DoT linearly and grants 10% burn to non-Mage', () {
      var s = _masterPath(
        CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          currentFloor: 200,
          highestFloor: 200,
          activePath: PathId.warrior, // non-Mage!
        ),
        PathId.mage,
      );
      s = CombatEngine.equipSocket(s, 0, PathId.mage);
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true).copyWith(
        enemyMaxHp: BigNum.normalize(1.0, 18),
        enemyCurrentHp: BigNum.normalize(1.0, 18),
      );

      // First hit at t=1.0s activates Ink Burn on non-Mage Warrior.
      final afterHit1 = _runTicks(s, 20, critRoll: (_) => false);
      expect(afterHit1.dotActive, isTrue);

      // Check DoT tick at t=2.0s vs t=6.0s: linear ramp (1 + 2.5*t) increases DoT damage!
      final dotAt2s = afterHit1.copyWith(
        floorCombatSeconds: 1.95,
        dotAccumulator: 0.96,
        attackAccumulator: 0.0,
      );
      final hpBefore2s = dotAt2s.enemyCurrentHp;
      final res2s = CombatEngine.tick(dotAt2s, critRoll: (_) => false).state;
      final dmg2s = (hpBefore2s - res2s.enemyCurrentHp).toDouble();

      final dotAt6s = afterHit1.copyWith(
        floorCombatSeconds: 5.95,
        dotAccumulator: 0.96,
        attackAccumulator: 0.0,
      );
      final hpBefore6s = dotAt6s.enemyCurrentHp;
      final res6s = CombatEngine.tick(dotAt6s, critRoll: (_) => false).state;
      final dmg6s = (hpBefore6s - res6s.enemyCurrentHp).toDouble();

      expect(dmg2s, greaterThan(0.0));
      expect(dmg6s / dmg2s, closeTo(16.0 / 6.0, 1e-4));
      expect(dmg6s, greaterThan(dmg2s * 2.5));

      // Floor change resets floorCombatSeconds to 0.
      final nextFloor = CombatEngine.spawnEnemyForFloor(
        res6s.copyWith(currentFloor: 201),
        resetFloorTimers: true,
      );
      expect(nextFloor.floorCombatSeconds, 0.0);
    });

    test(
      'Rogue Ultimate (Serrated Flurry): every 5th hit is guaranteed 4.0x crit',
      () {
        var s = _masterPath(
          CombatState.initial(nowEpochMs: baseEpoch).copyWith(
            currentFloor: 5,
            highestFloor: 100,
            activePath: PathId.warrior,
          ),
          PathId.rogue,
        );
        s = CombatEngine.equipSocket(s, 0, PathId.rogue);
        s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);
        // Give enemy huge HP so all 5 hits land on the same target.
        s = s.copyWith(
          enemyMaxHp: BigNum.normalize(1.0, 18),
          enemyCurrentHp: BigNum.normalize(1.0, 18),
        );

        // Run ticks until 4 hits land with critRoll ALWAYS false -> zero crits.
        var after4 = s;
        while (after4.hitCounter < 4) {
          after4 = CombatEngine.tick(after4, critRoll: (_) => false).state;
        }
        expect(after4.hitCounter, 4);
        expect(after4.lastCritTick, -1);

        // 5th hit: guaranteed crit even with critRoll returning false!
        final hpBefore5th = after4.enemyCurrentHp;
        var sawCrit = false;
        var cur = after4;
        while (cur.hitCounter < 5) {
          final r = CombatEngine.tick(cur, critRoll: (_) => false);
          cur = r.state;
          if (r.didCrit) sawCrit = true;
        }
        expect(sawCrit, isTrue);
        expect(cur.hitCounter, 5);

        final expected5th =
            (s.statSummary.totalFlatStrike *
                    s.statSummary.characterPowerMultiplier *
                    s.statSummary.globalResonance)
                .scale(
                  (1.0 + s.statSummary.strikePercentBonus) *
                      s.statSummary.critMultiplier *
                      4.0,
                )
                .toDouble();
        final dmg5th = (hpBefore5th - cur.enemyCurrentHp).toDouble();
        expect(dmg5th / expected5th, closeTo(1.0, 1e-4));
      },
    );

    test(
      'Scribe Ultimate (Palimpsest Scrape): cuts boss max HP by 25% at start',
      () {
        var s = _masterPath(
          CombatState.initial(nowEpochMs: baseEpoch)
              .copyWith(currentFloor: 10, highestFloor: 100),
          PathId.scribe,
        );
        s = CombatEngine.equipSocket(s, 0, PathId.scribe);
        s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

        expect(s.isBossEncounter, isTrue);
        expect(
          s.enemyMaxHp.toDouble(),
          closeTo(bossHealth(10).toDouble() * 0.75, 1e-4),
        );
        expect(s.enemyCurrentHp, s.enemyMaxHp);
      },
    );

    test('Cook Ultimate (Rush Hour Surge): +75% APS for opening 12.0s of boss fight', () {
      var s = _masterPath(
        CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          currentFloor: 20,
          highestFloor: 100,
          activePath: PathId.warrior,
        ),
        PathId.cook,
      );
      s = CombatEngine.equipSocket(s, 0, PathId.cook);
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true).copyWith(
        enemyMaxHp: BigNum.normalize(1.0, 20),
        enemyCurrentHp: BigNum.normalize(1.0, 20),
      );

      // First 12.0s (240 ticks) with +75% Rush Hour Surge (+ mastered Cook ramp)
      // yields significantly more hits than the next 12.0s after surge expires.
      final at12s = _runTicks(s, 240, critRoll: (_) => false);
      final at24s = _runTicks(at12s, 240, critRoll: (_) => false);
      final firstHalfHits = at12s.hitCounter;
      final secondHalfHits = at24s.hitCounter - at12s.hitCounter;
      expect(firstHalfHits, greaterThan(30));
      expect(firstHalfHits, greaterThan(secondHalfHits));
    });

    test('Blacksmith Ultimate (Masterwork Alloy): -20% upgrade cost & +35% global drops', () {
      var s = _masterPath(
        CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          currentFloor: 1,
          highestFloor: 100,
          activePath: PathId.warrior,
        ),
        PathId.blacksmith,
      );
      expect(s.costMultiplier, 1.0);
      expect(s.materialMultiplier, 1.0);
      expect(CombatEngine.nextStatCost(s).toDouble(), closeTo(5.0, 1e-9));

      s = CombatEngine.equipSocket(s, 0, PathId.blacksmith);
      expect(s.costMultiplier, closeTo(0.80, 1e-9));
      expect(s.materialMultiplier, closeTo(1.35, 1e-9));
      expect(CombatEngine.nextStatCost(s).toDouble(), closeTo(4.0, 1e-9));

      // Drops on Floor 100 with Masterwork Alloy are 1.35x base.
      final dropBase = floorMaterialDrop(100, materialMultiplier: 1.0);
      final dropAlloy = floorMaterialDrop(
        100,
        materialMultiplier: s.materialMultiplier,
      );
      expect(dropAlloy.toDouble(), closeTo(dropBase.toDouble() * 1.35, 2.0));
    });
  });

  group('Path Switching, Post-Mastery Play, Bulk Buy, Sockets & Wardrobe', () {
    test('free Path switching preserves progress and mastered Paths remain playable', () {
      var s = CombatState.initial(nowEpochMs: baseEpoch);
      s = _withStatLevel(s, PathId.warrior, 7);
      s = _withMaterial(s, PathId.warrior, BigNum.fromInt(250));
      final updatedPaths = Map<PathId, PathProgressState>.of(s.paths);
      updatedPaths[PathId.warrior] = updatedPaths[PathId.warrior]!.copyWith(
        level: 42,
        exp: BigNum.fromInt(123),
      );
      s = s.copyWith(
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
      );

      // Switch Warrior -> Mage -> Warrior with zero cost or progress loss.
      s = CombatEngine.switchPath(s, PathId.mage);
      expect(s.activePath, PathId.mage);
      expect(s.paths[PathId.warrior]!.level, 42);
      expect(s.paths[PathId.warrior]!.statLevel, 7);
      expect(s.materials[PathId.warrior.materialId], BigNum.fromInt(250));

      s = CombatEngine.switchPath(s, PathId.warrior);
      expect(s.activePath, PathId.warrior);
      expect(s.activePathProgress.level, 42);
      expect(s.activePathProgress.exp, BigNum.fromInt(123));

      // Mastered Path remains selectable and still drops materials while discarding EXP.
      var mastered = _masterPath(s, PathId.warrior, statLevel: 60);
      mastered = CombatEngine.spawnEnemyForFloor(
        mastered,
        resetFloorTimers: true,
      );
      final matBefore = mastered.activeMaterialAmount;
      final afterKill = _runTicks(mastered, 20, critRoll: (_) => false);
      expect(afterKill.activePathProgress.level, kMaxPathLevel);
      expect(afterKill.activePathProgress.exp, BigNum.zero);
      expect(afterKill.activeMaterialAmount > matBefore, isTrue);

      // Global Resonance (1.25^M) stacks multiplicatively alongside permanent Lv.100 growth.
      final base0 = CombatState.initial(nowEpochMs: baseEpoch);
      final mastered2 = _masterPath(
        _masterPath(base0, PathId.warrior),
        PathId.mage,
      );
      expect(
        mastered2.statSummary.globalResonance.ratioTo(
          base0.statSummary.globalResonance,
        ),
        closeTo(1.45 * 1.45, 1e-6),
      );
      expect(
        CombatEngine.estimateEffectiveDps(mastered2) >
            CombatEngine.estimateEffectiveDps(base0),
        isTrue,
      );
    });

    test('bulk stat upgrades support x1, x10, max, unaffordable no-op, and huge BigNum', () {
      // Exact 1x purchase at N=0 (cost = 5).
      var s = _withMaterial(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        BigNum.fromInt(5),
      );
      s = CombatEngine.upgradeActiveStat(s, StatBuyMode.x1);
      expect(s.activePathProgress.statLevel, 1);
      expect(s.activeMaterialAmount, BigNum.zero);

      // Unaffordable x10 is a no-op.
      final beforeFail = _withMaterial(s, PathId.warrior, BigNum.fromInt(20));
      final afterFail = CombatEngine.upgradeActiveStat(
        beforeFail,
        StatBuyMode.x10,
      );
      expect(afterFail.activePathProgress.statLevel, 1);
      expect(afterFail.activeMaterialAmount, BigNum.fromInt(20));

      // Affordable x10 from N=0: cost = 5 * (1.12^10 - 1) / 0.12 ≈ 87.74367.
      var s10 = _withMaterial(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        BigNum.fromInt(100),
      );
      s10 = CombatEngine.upgradeActiveStat(s10, StatBuyMode.x10);
      expect(s10.activePathProgress.statLevel, 10);
      expect(
        s10.activeMaterialAmount.toDouble(),
        closeTo(100 - 87.743675, 1e-3),
      );

      // Max buy with huge BigNum (1e100) runs in O(1) without overflow.
      final hugeBuy = CombatEngine.computeStatBulkBuy(
        currentStatLevel: 0,
        availableMaterial: BigNum.powBase(10.0, 100),
        costMultiplier: 1.0,
        mode: StatBuyMode.max,
      );
      expect(hugeBuy.levels, greaterThan(1900));
      expect(hugeBuy.totalCost <= BigNum.powBase(10.0, 100), isTrue);
    });

    test('Discipline Sockets unlock automatically per maxed class with mastery and uniqueness', () {
      var s = CombatState.initial(nowEpochMs: baseEpoch);

      // Locked when 0 classes are maxed (even at high floor).
      s = s.copyWith(highestFloor: 500);
      expect(CombatEngine.equipSocket(s, 0, PathId.warrior).sockets[0], isNull);

      // Maxing 1 class (Warrior) automatically unlocks Socket 0 only (Socket 1 still locked).
      s = _masterPath(s, PathId.warrior);
      s = CombatEngine.equipSocket(s, 0, PathId.warrior);
      expect(s.sockets[0], PathId.warrior);
      expect(CombatEngine.equipSocket(s, 1, PathId.rogue).sockets[1], isNull);

      // Maxing 6 classes unlocks Sockets 0..5 (beyond the old 5-socket limit).
      for (final p in const [
        PathId.rogue,
        PathId.scribe,
        PathId.cook,
        PathId.blacksmith,
        PathId.archer,
      ]) {
        s = _masterPath(s, p);
      }
      // Reject unmastered Mage and duplicate Warrior.
      expect(CombatEngine.equipSocket(s, 1, PathId.mage).sockets[1], isNull);
      expect(CombatEngine.equipSocket(s, 1, PathId.warrior).sockets[1], isNull);

      // Equipping distinct mastered Rogue in Socket 5 (6th socket) succeeds; clearing Socket 0 succeeds.
      s = CombatEngine.equipSocket(s, 5, PathId.rogue);
      expect(s.sockets[5], PathId.rogue);
      expect(s.equippedUltimates, {PathId.warrior, PathId.rogue});

      s = CombatEngine.equipSocket(s, 0, null);
      expect(s.sockets[0], isNull);
      expect(s.equippedUltimates, {PathId.rogue});
    });

    test(
      'Layer Wardrobe toggles visibility & draw order independently of sockets',
      () {
        var s = CombatState.initial(nowEpochMs: baseEpoch);
        s = _masterPath(s, PathId.warrior);
        s = _masterPath(s, PathId.mage);
        s = s.copyWith(highestFloor: 200);
        s = CombatEngine.equipSocket(s, 0, PathId.warrior);

        expect(s.visibleMasteredStrokes, [PathId.warrior, PathId.mage]);

        // Move Mage stroke behind Warrior (drawOrder 0).
        s = CombatEngine.reorderStroke(s, PathId.mage.strokeId, 0);
        expect(s.visibleMasteredStrokes, [PathId.mage, PathId.warrior]);

        // Hide Warrior stroke; Warrior Ultimate remains equipped in Socket 0.
        s = CombatEngine.toggleStrokeVisibility(s, PathId.warrior.strokeId);
        expect(s.visibleMasteredStrokes, [PathId.mage]);
        expect(s.sockets[0], PathId.warrior);
      },
    );
  });

  group('GameController (Riverpod + Drift in-memory)', () {
    late AppDatabase db;
    late ProviderContainer container;

    setUp(() {
      db = AppDatabase.inMemory();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          autoStartSimulationProvider.overrideWithValue(false),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test('initializes from Drift and persists player mutations across reload', () async {
      final controller = container.read(gameControllerProvider.notifier);
      await controller.initialize(nowEpochMs: baseEpoch);

      expect(container.read(gameControllerProvider).isLoaded, isTrue);
      expect(container.read(gameControllerProvider).combat.currentFloor, 1);

      // Seed mastered Warrior, Floor 100, and Iron Shavings directly in DB and reload.
      await (db.update(db.playerProfiles)..where((t) => t.id.equals(1))).write(
        const PlayerProfilesCompanion(
          currentFloor: Value(100),
          highestFloor: Value(100),
        ),
      );
      await (db.update(
        db.pathMasteries,
      )..where((t) => t.pathId.equals(PathId.warrior.id))).write(
        const PathMasteriesCompanion(
          currentLevel: Value(100),
          isMastered: Value(true),
          masteredAtEpochMs: Value(baseEpoch),
        ),
      );
      await (db.update(
        db.inventoryMaterials,
      )..where((t) => t.materialId.equals(PathId.warrior.materialId))).write(
        const InventoryMaterialsCompanion(
          amountMantissa: Value(5.0),
          amountExponent: Value(2), // 500
        ),
      );

      await controller.reloadFromDatabase();
      expect(container.read(gameControllerProvider).combat.highestFloor, 100);

      // Perform player actions and flush to SQLite.
      controller.upgradeActiveStat(StatBuyMode.x10);
      controller.equipSocket(0, PathId.warrior);
      controller.toggleAutoAdvance();
      controller.toggleStrokeVisibility(PathId.warrior.strokeId);
      controller.moveStrokeOrder(PathId.blacksmith.strokeId, 0);
      controller.setReduceFlash(true);
      controller.setHapticsEnabled(false);
      controller.setThemeMode('dark');
      controller.switchPath(PathId.rogue);
      await controller.flushToDatabase();

      // Verify persisted rows in a fresh ProviderContainer sharing the same DB.
      final container2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          autoStartSimulationProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container2.dispose);

      final c2 = container2.read(gameControllerProvider.notifier);
      await c2.reloadFromDatabase();
      final reloaded = container2.read(gameControllerProvider).combat;

      expect(reloaded.activePath, PathId.rogue);
      expect(reloaded.autoAdvance, isFalse);
      expect(reloaded.paths[PathId.warrior]!.statLevel, 10);
      expect(reloaded.sockets[0], PathId.warrior);
      expect(reloaded.reduceFlash, isTrue);
      expect(reloaded.hapticsEnabled, isFalse);
      expect(reloaded.themeMode, 'dark');
      expect(
        reloaded.strokes
            .firstWhere((st) => st.strokeId == PathId.warrior.strokeId)
            .isVisible,
        isFalse,
      );
      expect(
        reloaded.strokes
            .firstWhere((st) => st.strokeId == PathId.blacksmith.strokeId)
            .drawOrder,
        0,
      );
    });

    test('lifecycle pause/resume computes offline summary and handles clock rollback', () async {
      final controller = container.read(gameControllerProvider.notifier);
      await controller.initialize(nowEpochMs: baseEpoch);

      // Pause at baseEpoch, resume 10 minutes later -> Offline Summary shown.
      await controller.onAppLifecycleChanged(
        AppLifecycleState.paused,
        nowEpochMs: baseEpoch,
      );
      await controller.onAppLifecycleChanged(
        AppLifecycleState.resumed,
        nowEpochMs: baseEpoch + 600 * 1000,
      );

      final afterResume = container.read(gameControllerProvider);
      expect(afterResume.pendingOfflineSummary, isNotNull);
      expect(afterResume.pendingOfflineSummary!.shouldShowModal, isTrue);
      expect(
        afterResume.pendingOfflineSummary!.gainedMaterial > BigNum.zero,
        isTrue,
      );

      controller.dismissOfflineSummary();
      expect(
        container.read(gameControllerProvider).pendingOfflineSummary,
        isNull,
      );

      // Simulate negative clock jump on resume -> anomaly logged, zero gains.
      final matBeforeRollback = container
          .read(gameControllerProvider)
          .combat
          .activeMaterialAmount;
      await controller.onAppLifecycleChanged(
        AppLifecycleState.resumed,
        nowEpochMs: baseEpoch, // 10 min earlier than current lastEpochMs
      );
      final afterRollback = container.read(gameControllerProvider);
      expect(
        afterRollback.pendingOfflineSummary?.clockRollbackDetected,
        isTrue,
      );
      expect(afterRollback.combat.activeMaterialAmount, matBeforeRollback);
      expect(
        afterRollback.anomalyLog.any((a) => a.startsWith('clock_rollback:')),
        isTrue,
      );
    });
  });

  group('v2.0 Economy, Artifacts, Level-Up Growth & Combat VFX', () {
    test('Path level-up increases Base Strike, APS, Crit, and persists across switches', () {
      var s = CombatState.initial(nowEpochMs: baseEpoch);
      final initialSummary = s.statSummary;
      final initialDps = CombatEngine.estimateEffectiveDps(s);

      // Level Warrior from Lv. 1 -> Lv. 6 (+5 total level-ups)
      final updatedPaths = Map<PathId, PathProgressState>.of(s.paths);
      updatedPaths[PathId.warrior] = updatedPaths[PathId.warrior]!.copyWith(
        level: 6,
      );
      s = s.copyWith(
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
      );

      final boostedSummary = s.statSummary;
      final expectedStrikeDelta = characterLevelStrikeBonus(5).toDouble();
      expect(boostedSummary.totalPathLevelUps, 5);
      expect(
        boostedSummary.totalFlatStrike.toDouble() -
            initialSummary.totalFlatStrike.toDouble(),
        closeTo(expectedStrikeDelta, 1e-6),
      );
      expect(
        boostedSummary.attackSpeed - initialSummary.attackSpeed,
        closeTo(5 * kPathLevelUpApsBonus, 1e-9),
      );
      expect(CombatEngine.estimateEffectiveDps(s) > initialDps, isTrue);

      // Switch to Scribe -> earned Path level-up base stats remain intact!
      s = CombatEngine.switchPath(s, PathId.scribe);
      expect(s.statSummary.totalPathLevelUps, 5);
      expect(
        s.statSummary.totalFlatStrike.toDouble() -
            initialSummary.totalFlatStrike.toDouble(),
        closeTo(expectedStrikeDelta, 1e-6),
      );
    });

    test('emits floating damage numbers, red death fade, Gold, and Boss Seals on kills', () {
      var s = _withStatLevel(
        CombatState.initial(nowEpochMs: baseEpoch),
        PathId.warrior,
        200,
      ).copyWith(currentFloor: 10, highestFloor: 10);
      s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);

      // 1.0 APS -> 20 ticks delivers 1 hit and kills Floor 10 boss immediately
      final tickRes = CombatEngine.tick(
        _runTicks(s, 19, critRoll: (_) => false),
        dtSeconds: 0.05,
        nowEpochMs: baseEpoch + 1000,
        critRoll: (_) => false,
        dropRoll: () => 0.0, // force artifact drop
      );

      expect(tickRes.state.floatingDamages, isNotEmpty);
      expect(tickRes.state.enemyDeathProgress, closeTo(0.01, 1e-9));
      expect(tickRes.state.gold > BigNum.zero, isTrue);
      expect(tickRes.state.bossSeals, 1);
      expect(tickRes.droppedArtifact, isNotNull);
      expect(tickRes.state.artifactBag, hasLength(1));

      // Advance 6 more ticks (0.30s > 0.25s) -> death fade completes cleanly
      final afterFade = _runTicks(tickRes.state, 6, critRoll: (_) => false);
      expect(afterFade.enemyDeathProgress, 0.0);
    });

    test('equips, enhances, locks, auto-salvages, reforges, and upgrades Gold/Shrines', () {
      var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
        gold: BigNum.fromInt(1000),
        bossSeals: 10,
        inkDust: BigNum.fromInt(500),
        reforgeStones: 3,
      );

      // Gold Base Strike upgrade
      s = CombatEngine.upgradeBaseStat(s, BaseStatType.strike);
      expect(s.baseStatLevels[BaseStatType.strike], 1);
      expect(s.gold < BigNum.fromInt(1000), isTrue);

      // Boss Seal Shrine upgrade (+2s Boss Timer)
      s = CombatEngine.upgradeShrine(s, ShrineType.bossTimer);
      expect(s.shrineLevels[ShrineType.bossTimer], 1);
      expect(s.statSummary.bossTimerSeconds, closeTo(32.0, 1e-9));

      // Tutorial starter artifact equip + enhance + lock + salvage guard
      s = CombatEngine.grantTutorialStarterArtifact(s);
      expect(s.artifactBag, hasLength(1));
      s = CombatEngine.equipArtifact(s, 'tutorial_starter_weapon');
      expect(s.equippedArtifacts[ArtifactSlot.weapon], isNotNull);
      expect(s.artifactBag, isEmpty);

      s = CombatEngine.enhanceArtifact(s, 'tutorial_starter_weapon');
      expect(s.equippedArtifacts[ArtifactSlot.weapon]!.enhanceLevel, 1);
      s = CombatEngine.toggleArtifactLock(s, 'tutorial_starter_weapon');
      expect(s.equippedArtifacts[ArtifactSlot.weapon]!.isLocked, isTrue);
      s = CombatEngine.unequipArtifact(s, ArtifactSlot.weapon);
      expect(s.artifactBag, hasLength(1));

      // Locked item is protected from salvageAllUnlocked
      s = CombatEngine.salvageAllUnlocked(s);
      expect(s.artifactBag, hasLength(1));

      // Unlock and salvage -> awards Ink Dust
      final dustBefore = s.inkDust;
      s = CombatEngine.toggleArtifactLock(s, 'tutorial_starter_weapon');
      s = CombatEngine.salvageAllUnlocked(s);
      expect(s.artifactBag, isEmpty);
      expect(s.inkDust > dustBefore, isTrue);
    });
  });

  group('v2.5.0 Class-Locked Loadouts, Automation & Economy', () {
    ArtifactItem mkArt(
      String id,
      PathId path,
      ArtifactSlot slot, {
      ArtifactRarity rarity = ArtifactRarity.red,
      int enhanceLevel = 0,
      bool isLocked = false,
      double mainVal = 10.0,
    }) {
      return ArtifactItem(
        id: id,
        setPath: path,
        slot: slot,
        rarity: rarity,
        itemFloor: 1,
        enhanceLevel: enhanceLevel,
        isLocked: isLocked,
        mainStat: ArtifactStatRoll(
          type: slot.mainStatPool.first,
          value: mainVal,
        ),
        substats: const <ArtifactStatRoll>[],
      );
    }

    test('kill drops are strictly class-locked to activePath', () {
      for (final path in <PathId>[PathId.warrior, PathId.mage, PathId.scribe]) {
        var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          activePath: path,
          baseStatLevels: const <BaseStatType, int>{
            BaseStatType.strike: 200,
            BaseStatType.attackSpeed: 0,
            BaseStatType.critChance: 0,
            BaseStatType.critMultiplier: 0,
            BaseStatType.goldGain: 0,
          },
        );
        s = CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);
        final res = CombatEngine.tick(
          _runTicks(s, 19, critRoll: (_) => false),
          dtSeconds: 0.05,
          nowEpochMs: baseEpoch + 1000,
          critRoll: (_) => false,
          dropRoll: () => 0.0,
        );
        expect(res.droppedArtifact, isNotNull);
        expect(res.droppedArtifact!.setPath, path);
      }
    });

    test('rejects off-class equip and swaps independent 5-slot loadouts on Path switch', () {
      final wWeapon = mkArt('w_wpn', PathId.warrior, ArtifactSlot.weapon);
      final mWeapon = mkArt('m_wpn', PathId.mage, ArtifactSlot.weapon);

      var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
        artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[
          wWeapon,
          mWeapon,
        ]),
      );

      // Warrior cannot equip Mage weapon
      final rejected = CombatEngine.equipArtifact(s, 'm_wpn');
      expect(identical(rejected, s), isTrue);
      expect(rejected.equippedArtifacts[ArtifactSlot.weapon], isNull);

      // Warrior equips Warrior weapon
      s = CombatEngine.equipArtifact(s, 'w_wpn');
      expect(s.equippedArtifacts[ArtifactSlot.weapon]?.id, 'w_wpn');
      expect(s.activeClassBag, isEmpty);

      // Switch to Mage -> Warrior weapon stays on Warrior, Mage slot is empty
      s = CombatEngine.switchPath(s, PathId.mage);
      expect(s.equippedArtifacts[ArtifactSlot.weapon], isNull);
      expect(
        s.equippedArtifactsByPath[PathId.warrior]![ArtifactSlot.weapon]?.id,
        'w_wpn',
      );
      expect(s.activeClassBag.map((a) => a.id), <String>['m_wpn']);

      // Mage equips Mage weapon
      s = CombatEngine.equipArtifact(s, 'm_wpn');
      expect(s.equippedArtifacts[ArtifactSlot.weapon]?.id, 'm_wpn');

      // Switch back to Warrior -> Warrior weapon is active again
      s = CombatEngine.switchPath(s, PathId.warrior);
      expect(s.equippedArtifacts[ArtifactSlot.weapon]?.id, 'w_wpn');
    });

    test(
      'persists independent per-class loadouts and maps legacy rows by setPath',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.seedInitialData(nowEpochMs: baseEpoch);

        // Insert equipped Warrior weapon + equipped Mage weapon (simulates legacy or multi-class save)
        await db
            .into(db.artifactItems)
            .insert(
              ArtifactItemsCompanion.insert(
                id: 'db_w_wpn',
                setPathId: 'warrior',
                slotId: 'weapon',
                rarityId: 'red',
                itemFloor: 1,
                equippedSlotId: const Value('weapon'),
                mainStatType: 'flat_strike',
                mainStatValue: 12.0,
                substatsJson: '[]',
              ),
            );
        await db
            .into(db.artifactItems)
            .insert(
              ArtifactItemsCompanion.insert(
                id: 'db_m_wpn',
                setPathId: 'mage',
                slotId: 'weapon',
                rarityId: 'orange',
                itemFloor: 15,
                equippedSlotId: const Value('weapon'),
                mainStatType: 'flat_strike',
                mainStatValue: 20.0,
                substatsJson: '[]',
              ),
            );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            autoStartSimulationProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(gameControllerProvider.notifier);
        await controller.initialize(nowEpochMs: baseEpoch);

        final loaded = container.read(gameControllerProvider).combat;
        expect(loaded.activePath, PathId.warrior);
        expect(loaded.equippedArtifacts[ArtifactSlot.weapon]?.id, 'db_w_wpn');
        expect(
          loaded.equippedArtifactsByPath[PathId.mage]![ArtifactSlot.weapon]?.id,
          'db_m_wpn',
        );

        // Flush and verify both classes' equipped rows survive round-trip
        await controller.flushToDatabase();
        final rows = await db.getAllArtifactRows();
        expect(rows.map((r) => r.id).toSet(), <String>{'db_w_wpn', 'db_m_wpn'});
      },
    );

    test('equipBestArtifacts equips highest powerScore per slot for active class only', () {
      final weakW = mkArt(
        'w_weak',
        PathId.warrior,
        ArtifactSlot.weapon,
        mainVal: 5.0,
      );
      final strongW = mkArt(
        'w_strong',
        PathId.warrior,
        ArtifactSlot.weapon,
        rarity: ArtifactRarity.blue,
        mainVal: 40.0,
      );
      final inkW = mkArt(
        'w_ink',
        PathId.warrior,
        ArtifactSlot.inkstone,
        mainVal: 15.0,
      );
      final rainbowMage = mkArt(
        'm_rainbow',
        PathId.mage,
        ArtifactSlot.weapon,
        rarity: ArtifactRarity.rainbow,
        mainVal: 500.0,
      );

      var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
        artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[
          weakW,
          strongW,
          inkW,
          rainbowMage,
        ]),
      );
      s = CombatEngine.equipArtifact(s, 'w_weak');
      expect(s.equippedArtifacts[ArtifactSlot.weapon]?.id, 'w_weak');

      s = CombatEngine.equipBestArtifacts(s);
      expect(s.equippedArtifacts[ArtifactSlot.weapon]?.id, 'w_strong');
      expect(s.equippedArtifacts[ArtifactSlot.inkstone]?.id, 'w_ink');
      // Displaced weakW returned to bag, off-class rainbowMage untouched in bag
      expect(s.artifactBag.map((a) => a.id).toSet(), <String>{
        'w_weak',
        'm_rainbow',
      });
    });

    test('autoUpgradeArtifacts enhances lowest-level equipped pieces, stops at per-rarity cap or when unaffordable', () {
      final wpn = mkArt(
        'w1',
        PathId.warrior,
        ArtifactSlot.weapon,
        rarity: ArtifactRarity.red,
        enhanceLevel: 0,
      );
      final ink = mkArt(
        'w2',
        PathId.warrior,
        ArtifactSlot.inkstone,
        rarity: ArtifactRarity.orange,
        enhanceLevel: 2,
      );

      var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
        inkDust: BigNum.fromInt(
          25,
        ), // Enough for +0->+1 (10) and +1->+2 (11), leaves 4
        artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[wpn, ink]),
      );
      s = CombatEngine.equipArtifact(s, 'w1');
      s = CombatEngine.equipArtifact(s, 'w2');

      // Toggle on -> immediately upgrades lowest level (w1: 0 -> 1 -> 2), stops when unaffordable
      s = CombatEngine.setAutoUpgradeArtifacts(s, true);
      expect(s.autoUpgradeArtifacts, isTrue);
      expect(s.equippedArtifacts[ArtifactSlot.weapon]!.enhanceLevel, 2);
      expect(s.equippedArtifacts[ArtifactSlot.inkstone]!.enhanceLevel, 2);
      expect(s.inkDust.toDouble(), closeTo(4.0, 1e-9));

      // Huge dust + salvage triggers per-rarity caps cleanly (Red +5, Orange +10)
      final extra = mkArt('w_junk', PathId.warrior, ArtifactSlot.mantle);
      s = s.copyWith(
        inkDust: BigNum.fromInt(1000000),
        artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[extra]),
      );
      s = CombatEngine.salvageArtifact(s, 'w_junk');
      expect(
        s.equippedArtifacts[ArtifactSlot.weapon]!.enhanceLevel,
        ArtifactRarity.red.maxEnhanceLevel,
      );
      expect(
        s.equippedArtifacts[ArtifactSlot.inkstone]!.enhanceLevel,
        ArtifactRarity.orange.maxEnhanceLevel,
      );
    });

    test(
      'salvageAllUnlocked only salvages active class unlocked bag items',
      () {
        final wUnlocked = mkArt('w_open', PathId.warrior, ArtifactSlot.weapon);
        final wLocked = mkArt(
          'w_lock',
          PathId.warrior,
          ArtifactSlot.inkstone,
          isLocked: true,
        );
        final mUnlocked = mkArt('m_open', PathId.mage, ArtifactSlot.weapon);

        var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          artifactBag: List<ArtifactItem>.unmodifiable(<ArtifactItem>[
            wUnlocked,
            wLocked,
            mUnlocked,
          ]),
        );

        expect(s.activeClassBag.map((a) => a.id).toSet(), <String>{
          'w_open',
          'w_lock',
        });

        s = CombatEngine.salvageAllUnlocked(s);
        expect(s.artifactBag.map((a) => a.id).toSet(), <String>{
          'w_lock',
          'm_open',
        });
        expect(s.inkDust > BigNum.zero, isTrue);
      },
    );

    test('specialtyBuyMode updates via engine and controller', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          autoStartSimulationProvider.overrideWithValue(false),
        ],
      );
      addTearDown(container.dispose);

      final controller = container.read(gameControllerProvider.notifier);
      await controller.initialize(nowEpochMs: baseEpoch);

      expect(
        container.read(gameControllerProvider).combat.specialtyBuyMode,
        StatBuyMode.x1,
      );
      controller.setSpecialtyBuyMode(StatBuyMode.max);
      await controller.flushToDatabase();
      expect(
        container.read(gameControllerProvider).combat.specialtyBuyMode,
        StatBuyMode.max,
      );
    });

    test('live kill drops scale with ClassLevelMatMult at L=1 vs L=100', () {
      CombatState buildAtLevel(int level) {
        var s = CombatState.initial(nowEpochMs: baseEpoch).copyWith(
          currentFloor: 29,
          highestFloor: 29,
          baseStatLevels: const <BaseStatType, int>{
            BaseStatType.strike: 100000,
            BaseStatType.attackSpeed: 0,
            BaseStatType.critChance: 0,
            BaseStatType.critMultiplier: 0,
            BaseStatType.goldGain: 0,
          },
        );
        final updatedPaths = Map<PathId, PathProgressState>.of(s.paths);
        updatedPaths[PathId.warrior] = updatedPaths[PathId.warrior]!.copyWith(
          level: level,
          isMastered: level >= kMaxPathLevel,
        );
        s = s.copyWith(
          paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
        );
        return CombatEngine.spawnEnemyForFloor(s, resetFloorTimers: true);
      }

      CombatState runUntilOneKill(CombatState start) {
        var cur = start;
        for (var i = 0; i < 40 && cur.floorKills == 0; i++) {
          cur = CombatEngine.tick(
            cur,
            dtSeconds: 0.05,
            nowEpochMs: cur.lastEpochMs + 50,
            critRoll: (_) => false,
            dropRoll: () => 1.0,
          ).state;
        }
        return cur;
      }

      final lv1 = runUntilOneKill(buildAtLevel(1));
      final lv100 = runUntilOneKill(buildAtLevel(100));
      expect(lv1.floorKills, 1);
      expect(lv100.floorKills, 1);
      expect(lv1.activeMaterialAmount > BigNum.zero, isTrue);
      expect(
        lv100.activeMaterialAmount.toDouble() /
            lv1.activeMaterialAmount.toDouble(),
        closeTo(5.95, 0.15),
      );
    });

    test('CombatState caches statSummary across non-stat ticks and invalidates on stat mutations', () {
      final s0 = CombatState.initial(nowEpochMs: baseEpoch);
      final summary0 = s0.statSummary;
      expect(identical(s0.statSummary, summary0), isTrue);

      // Non-kill combat tick preserves cached statSummary.
      final afterTick = CombatEngine.tick(
        s0,
        dtSeconds: 0.05,
        critRoll: (_) => false,
      ).state;
      expect(identical(afterTick.statSummary, summary0), isTrue);

      // Stat-mutating change invalidates cache and recomputes.
      final upgraded = CombatEngine.upgradeBaseStat(
        afterTick.copyWith(gold: BigNum.fromInt(1000)),
        BaseStatType.strike,
      );
      expect(identical(upgraded.statSummary, summary0), isFalse);
      expect(
        upgraded.statSummary.totalFlatStrike > summary0.totalFlatStrike,
        isTrue,
      );
    });
  });
}
