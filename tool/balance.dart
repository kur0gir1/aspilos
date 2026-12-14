import 'dart:io';

import 'package:aspilos/domain/combat_engine.dart';
import 'package:aspilos/domain/combat_state.dart';
import 'package:aspilos/domain/offline_projection.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/domain/training.dart';

/// Fixed epoch, one unlocked Path per fresh account, no purchases or pulls.
/// Run with dart tool/balance.dart [minutes]. Output is CSV.
void main(List<String> args) {
  final minutes = args.isEmpty ? 30 : int.parse(args.single);
  if (minutes < 1 || minutes > 1440) {
    throw ArgumentError('Choose 1–1440 minutes');
  }
  const start = 1767225600000;
  stdout.writeln(
    'path,minutes,highest_floor,first_boss_seconds,level,training_dps,gold_remaining,offline_floor_after_12h',
  );
  for (final path in PathId.values) {
    var s = CombatState.initial(nowEpochMs: start);
    s = s.copyWith(
      activePath: path,
      paths: {...s.paths, path: s.paths[path]!.copyWith(isUnlocked: true)},
    );
    var charge = 0;
    int? boss;
    for (var i = 1; i <= minutes * 1200; i++) {
      final step = CombatEngine.step(s, charge, nowEpochMs: start + 50 * i);
      charge = step.charge;
      s = step.state;
      if (s.highestFloor > 10) {
        boss ??= (i / 20).ceil();
      }
      if (i % 100 == 0) {
        s = CombatEngine.equipBestArtifacts(s);
        s = CombatEngine.upgradeActiveStat(s, StatBuyMode.max);
        for (var n = 0; n < 10; n++) {
          final best = CombatEngine.bestDamageUpgrade(s);
          if (best == null) break;
          s = CombatEngine.upgradeBaseStat(s, best);
        }
        s = CombatEngine.retryIfReady(s);
      }
    }
    final stats = s.statSummary;
    final away = OfflineProjectionService.project(
      OfflineProjectionInput(
        lastEpochMs: s.lastEpochMs,
        nowEpochMs: s.lastEpochMs + 43200000,
        currentFloor: s.currentFloor,
        highestFloor: s.highestFloor,
        floorKills: s.floorKills,
        autoAdvance: s.autoAdvance,
        dpsCached: CombatEngine.estimateEffectiveDps(s),
        activePathLevel: s.activePathProgress.level,
        activePathExp: s.activePathProgress.exp,
        activePathMastered: s.activePathProgress.isMastered,
        equippedUltimates: s.equippedUltimates,
        armorShred: s.armorShred,
        bossTimerSeconds: stats.bossTimerSeconds,
        materialMultiplier: stats.materialMultiplier,
        goldMultiplier: stats.goldMultiplier,
        offlineCapSeconds: stats.offlineCapSeconds,
      ),
    );
    stdout.writeln(
      '${path.id},$minutes,${s.highestFloor},${boss ?? ""},${s.activePathProgress.level},${train((s, 30)).dps.formatCompact()},${s.gold.formatCompact()},${away.newHighestFloor}',
    );
  }
}
