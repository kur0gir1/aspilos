import 'bignum.dart';
import 'combat_engine.dart';
import 'combat_state.dart';

class TrainingReport {
  const TrainingReport(this.seconds, this.damage, this.path);
  final int seconds;
  final Map<String, BigNum> damage;
  final String path;
  BigNum get total => damage.values.fold(BigNum.zero, (a, b) => a + b);
  BigNum get dps => total.scale(1 / seconds);
}

/// Fixed seed, ordinary unarmored target and fresh cooldowns for every run.
TrainingReport train((CombatState, int) input) {
  final (original, seconds) = input;
  if (!const [10, 30, 60].contains(seconds)) throw ArgumentError.value(seconds);
  final hp = BigNum.normalize(
    1,
    original.statSummary.effectiveDps.exponent + 30,
  );
  var s = CombatEngine.spawnEnemyForFloor(
    original.copyWith(
      currentFloor: 1,
      floorKills: 0,
      clearActiveGrandTrial: true,
      hitCounter: 0,
      tickCount: 0,
      skillCooldownRemaining: 0,
      ultimateTimerAccumulator: 0,
      summonAccumulator: 0,
      enemyDeathProgress: 0,
      dotActive: false,
      overResonanceRemaining: 0,
      inkTension: 0,
      combatLog: const [],
      floatingDamages: const [],
    ),
    resetFloorTimers: true,
  ).copyWith(enemyMaxHp: hp, enemyCurrentHp: hp);
  final damage = <String, BigNum>{};
  void record(String key, BigNum value) =>
      damage[key] = (damage[key] ?? BigNum.zero) + value;
  var charge = 0;
  for (var i = 0; i < seconds * 20; i++) {
    final step = CombatEngine.step(s, charge, recordDamage: record);
    s = step.state;
    charge = step.charge;
  }
  return TrainingReport(seconds, damage, s.activePath.displayName);
}
