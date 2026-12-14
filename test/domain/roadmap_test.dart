import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/data/journal_store.dart';
import 'package:aspilos/data/save_portability_service.dart';
import 'package:aspilos/domain/artifact.dart';
import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/combat_engine.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/formulas.dart';
import 'package:aspilos/domain/grand_trial.dart';
import 'package:aspilos/domain/journal.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/domain/training.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final initial = CombatState.initial(nowEpochMs: 0);
  test(
    'preset swaps owned gear and sockets without duplicating missing gear',
    () {
      final item = ArtifactItem(
        id: 'one',
        setPath: initial.activePath,
        slot: ArtifactSlot.weapon,
        rarity: ArtifactRarity.red,
        itemFloor: 1,
        enhanceLevel: 0,
        isLocked: true,
        mainStat: const ArtifactStatRoll(
          type: ArtifactStatType.flatStrike,
          value: 10,
        ),
        substats: const [],
      );
      final state = initial.copyWith(
        artifactBag: [item],
        paths: {
          ...initial.paths,
          PathId.mage: initial.paths[PathId.mage]!.copyWith(
            level: 100,
            isMastered: true,
          ),
        },
      );
      final equipped = CombatEngine.equipSocket(
        CombatEngine.equipArtifact(state, item.id),
        0,
        PathId.mage,
      );
      final saved = CombatEngine.saveBuild(equipped, 'Farm');
      final empty = CombatEngine.equipSocket(
        CombatEngine.unequipArtifact(saved, ArtifactSlot.weapon),
        0,
        null,
      );
      final restored = CombatEngine.restoreBuild(empty, 'Farm')!;
      expect(restored.sockets.first, PathId.mage);
      expect(restored.equippedArtifacts[ArtifactSlot.weapon]?.id, 'one');
      expect(restored.artifactBag, isEmpty);
      expect(
        CombatEngine.restoreBuild(
          empty.copyWith(artifactBag: const []),
          'Farm',
        ),
        isNull,
      );
    },
  );
  test('journal survives JSON export and pre-import recovery', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    await db.seedInitialData(nowEpochMs: 1);
    final base = await SavePortabilityService.exportSave(db);
    final j = CombatEngine.saveBuild(
      initial,
      'Climb',
    ).journal.advance(100, kill: true, path: PathId.values.last);
    await JournalStore.write(db, j);
    await SavePortabilityService.importSave(db, base, keepBackup: true);
    expect((await JournalStore.read(db)).builds, isEmpty);
    await SavePortabilityService.importSave(
      db,
      (await SavePortabilityService.recoverySaves(db)).single,
    );
    expect((await JournalStore.read(db)).toJson(), j.toJson());
  });
  test('daily goals pay once and reset at UTC midnight without losing elite records', () {
    final before = initial.copyWith(
      journal: const Journal(kills: 19, elites: 1),
      enemyCurrentHp: BigNum.one,
      attackAccumulator: 1,
    );
    final after = CombatEngine.tick(before, critRoll: (_) => false).state;
    expect(after.oracleInk - before.oracleInk, 11);
    final second = CombatEngine.tick(
      after.copyWith(enemyCurrentHp: BigNum.one, attackAccumulator: 1),
    ).state;
    expect(second.oracleInk - after.oracleInk, 1);
    final next = second.journal.advance(Duration.millisecondsPerDay);
    expect(next.kills, 0);
    expect(next.elites, 1);
    expect(next.advance(0, kill: true), same(next));
  });
  test(
    'weekly completion pays once, excludes abandoned runs and rotates Monday',
    () {
      final trial = initial.journal.featured;
      CombatState prepared(CombatState s) => s.copyWith(
        activeGrandTrial: ActiveGrandTrialState.start(trial).copyWith(
          elapsedSeconds: 59.99,
          timeRemaining: .01,
          totalDamageDealt: BigNum.fromInt(10001),
        ),
      );
      final abandoned = CombatEngine.abandonGrandTrial(prepared(initial));
      expect(abandoned.journal.weekWon, -1);
      final first = CombatEngine.tick(prepared(initial)).state;
      expect(
        first.relicShards -
            initial.relicShards -
            first.lastGrandTrialResult!.gainedRelicShards,
        25,
      );
      final second = CombatEngine.tick(prepared(first)).state;
      expect(
        second.relicShards - first.relicShards,
        second.lastGrandTrialResult!.gainedRelicShards,
      );
      expect(
        second.journal.advance(4 * Duration.millisecondsPerDay).featured,
        isNot(trial),
      );
    },
  );
  test('elite HP, gold and record are granted on the same kill', () {
    final elite = CombatEngine.spawnEnemyForFloor(
      initial.copyWith(currentFloor: 3, floorKills: 7),
    );
    expect(elite.enemyMaxHp.ratioTo(mobHealth(3)), closeTo(1.75, .001));
    final result = CombatEngine.tick(
      elite.copyWith(attackAccumulator: 1, enemyCurrentHp: BigNum.one),
    ).state;
    expect(result.journal.elites, 1);
    expect(result.isElite, isFalse);
    expect(
      (result.gold - elite.gold).ratioTo(
        goldDrop(3, goldMultiplier: elite.statSummary.goldMultiplier),
      ),
      closeTo(3, .001),
    );
  });
  test('codex thresholds refresh cached bonuses once and gilded encounters pay eightfold', () {
    final before = initial.statSummary;
    final unlocked = initial.copyWith(
      journal: const Journal(elites: 10, bosses: 10),
    );
    expect(
      unlocked.statSummary.goldMultiplier - before.goldMultiplier,
      closeTo(.05, .0001),
    );
    expect(
      unlocked.statSummary.materialMultiplier - before.materialMultiplier,
      closeTo(.05, .0001),
    );
    final rare = CombatEngine.spawnEnemyForFloor(
      initial.copyWith(currentFloor: 21, floorKills: 7),
    );
    final killed = CombatEngine.tick(
      rare.copyWith(enemyCurrentHp: BigNum.one, attackAccumulator: 1),
    ).state;
    expect(
      (killed.gold - rare.gold).ratioTo(
        goldDrop(21, goldMultiplier: rare.statSummary.goldMultiplier),
      ),
      closeTo(8, .001),
    );
  });
  test('training is deterministic and leaves live state unchanged', () {
    final report = train((initial, 30));
    expect(report.damage.containsKey('Ink Burst'), isTrue);
    expect(report.dps, train((initial.copyWith(tickCount: 950), 30)).dps);
    expect(initial.tickCount, 0);
    expect(initial.journal.kills, 0);
  });
}
