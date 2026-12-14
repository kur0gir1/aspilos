import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/grand_trial.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/training_panel.dart';

/// Unlimited 60-second background Monolith Grand Trials window.
class GrandTrialsWindow extends ConsumerWidget {
  const GrandTrialsWindow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final journal = combat.journal;
    final active = combat.activeGrandTrial;
    final lastResult = combat.lastGrandTrialResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Icon(Icons.temple_buddhist, size: 18, color: colors.inkPrimary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GRAND TRIALS · 60s MONOLITHS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                          color: colors.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Runs in the background while floor combat continues. '
                        'Rewards scale with total damage dealt (even if abandoned early).',
                        style: TextStyle(fontSize: 11, color: colors.inkMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const TrainingPanel(),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'DAILY SCROLL · ${journal.completed}/3',
              style: TextStyle(
                fontSize: 12,
                color: colors.inkPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            children: [
              Text(
                '10 Oracle Ink per goal · auto-awarded · resets at 00:00 UTC',
                style: TextStyle(fontSize: 11, color: colors.inkMuted),
              ),
              for (final (label, n, target) in [
                ('Defeats', journal.kills, journal.killGoal),
                ('Ticks with a critical hit', journal.crits, journal.critGoal),
                ('Paths with a kill', journal.pathCount, 2),
              ])
                ListTile(
                  dense: true,
                  title: Text(label),
                  trailing: Text(n >= target ? 'Done' : '$n / $target'),
                ),
            ],
          ),
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WEEKLY · ${journal.featured.displayName}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.inkPrimary,
                  ),
                ),
                Text(
                  journal.weekWon == journal.week
                      ? 'Complete · +25 Relic Shards'
                      : 'Finish a full Tier 1+ run for 25 Relic Shards. Rotates Monday UTC.',
                  style: TextStyle(fontSize: 11, color: colors.inkBody),
                ),
                if (active == null && journal.weekWon != journal.week)
                  TextButton(
                    onPressed: () =>
                        controller.startGrandTrial(journal.featured),
                    child: const Text('Challenge'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (lastResult != null) ...[
            _TrialResultCard(
              result: lastResult,
              colors: colors,
              onDismiss: controller.dismissGrandTrialResult,
              onRetry: () {
                if (combat.hapticsEnabled) HapticFeedback.selectionClick();
                controller.startGrandTrial(lastResult.trialId);
              },
            ),
            const SizedBox(height: 8),
          ],
          for (final trialId in GrandTrialId.values) ...[
            _TrialMonolithCard(
              trialId: trialId,
              record:
                  combat.grandTrials[trialId] ??
                  GrandTrialRecordState(trialId: trialId),
              activeTrial: active?.trialId == trialId ? active : null,
              anyTrialActive: active != null,
              colors: colors,
              onStart: () {
                if (combat.hapticsEnabled) HapticFeedback.selectionClick();
                controller.startGrandTrial(trialId);
              },
              onAbandon: () {
                if (combat.hapticsEnabled) HapticFeedback.mediumImpact();
                controller.abandonGrandTrial();
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _TrialResultCard extends StatelessWidget {
  const _TrialResultCard({
    required this.result,
    required this.colors,
    required this.onDismiss,
    required this.onRetry,
  });

  final GrandTrialRunResult result;
  final AspilosColors colors;
  final VoidCallback onDismiss;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return DryBrushFrame(
      backgroundColor: colors.surfaceRecessed,
      borderColor: colors.statusSuccess,
      isSelected: true,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${result.wasAbandoned ? "TRIAL SETTLED" : "TRIAL COMPLETE"} · ${result.trialId.displayName.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: colors.statusSuccess,
                  ),
                ),
              ),
              if (result.newPersonalBest)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  color: colors.statusSuccess,
                  child: const Text(
                    'NEW BEST',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFFFFFFFF),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Damage Dealt: ${result.totalDamage.formatCompact()}  •  '
            'Avg DPS: ${result.averageDps.formatCompact()}/s  •  '
            'Tier ${result.tierReached}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.inkPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _RewardChip(
                label: '+${result.gainedMaterials.formatCompact()} Mat',
                colors: colors,
              ),
              _RewardChip(
                label: '+${result.gainedGold.formatCompact()} Gold',
                colors: colors,
              ),
              _RewardChip(
                label: '+${result.gainedInkDust.formatCompact()} Dust',
                colors: colors,
              ),
              _RewardChip(
                label: '+${result.gainedReforgeStones} Reforge',
                colors: colors,
              ),
              if (result.gainedOracleInk > 0)
                _RewardChip(
                  label: '+${result.gainedOracleInk} Oracle Ink',
                  colors: colors,
                  highlight: true,
                ),
              if (result.gainedRelicShards > 0)
                _RewardChip(
                  label: '+${result.gainedRelicShards} Relic Shards',
                  colors: colors,
                  highlight: true,
                ),
              if (result.gainedBossSeals > 0)
                _RewardChip(
                  label: '+${result.gainedBossSeals} Boss Seals',
                  colors: colors,
                  highlight: true,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 40),
                    backgroundColor: colors.inkPrimary,
                    foregroundColor: colors.onInkPrimary,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: onRetry,
                  child: const Text('RUN AGAIN'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 40),
                  foregroundColor: colors.inkPrimary,
                  side: BorderSide(color: colors.borderControl, width: 1.5),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: onDismiss,
                child: const Text('DISMISS'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  const _RewardChip({
    required this.label,
    required this.colors,
    this.highlight = false,
  });

  final String label;
  final AspilosColors colors;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: highlight ? colors.inkPrimary : colors.canvasBg,
        border: Border.all(
          color: highlight ? colors.inkPrimary : colors.borderControl,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: highlight ? colors.onInkPrimary : colors.inkPrimary,
        ),
      ),
    );
  }
}

class _TrialMonolithCard extends StatelessWidget {
  const _TrialMonolithCard({
    required this.trialId,
    required this.record,
    required this.activeTrial,
    required this.anyTrialActive,
    required this.colors,
    required this.onStart,
    required this.onAbandon,
  });

  final GrandTrialId trialId;
  final GrandTrialRecordState record;
  final ActiveGrandTrialState? activeTrial;
  final bool anyTrialActive;
  final AspilosColors colors;
  final VoidCallback onStart;
  final VoidCallback onAbandon;

  @override
  Widget build(BuildContext context) {
    final active = activeTrial;
    if (active != null) {
      final currentTier = grandTrialTierForDamage(active.totalDamageDealt);
      final nextBracket = grandTrialBracketForTier(currentTier + 1);
      final progress = active.totalDamageDealt
          .ratioTo(nextBracket.damageThreshold)
          .clamp(0.0, 1.0);
      final urgent = active.timeRemaining < 10.0;

      return DryBrushFrame(
        backgroundColor: colors.surfaceRecessed,
        borderColor: urgent ? colors.statusDanger : colors.inkPrimary,
        isSelected: true,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'LIVE · ${trialId.displayName.toUpperCase()}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: colors.inkPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  color: urgent ? colors.statusDanger : colors.inkPrimary,
                  child: Text(
                    '${active.timeRemaining.toStringAsFixed(1)}s',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                      color: urgent
                          ? const Color(0xFFFFFFFF)
                          : colors.onInkPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (trialId.hasAlternatingBarrier) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                color: active.isBarrierActive
                    ? colors.statusWarning.withValues(alpha: 0.16)
                    : colors.statusSuccess.withValues(alpha: 0.16),
                child: Text(
                  active.isBarrierActive
                      ? '[INK BARRIER · -90% DMG] Switches in ${active.cycleTimeRemaining.toStringAsFixed(1)}s'
                      : '[EXPOSED PARCHMENT · 2.25× BURST!] Switches in ${active.cycleTimeRemaining.toStringAsFixed(1)}s',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: active.isBarrierActive
                        ? colors.statusWarning
                        : colors.statusSuccess,
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL DAMAGE (RUNNING IN BACKGROUND)',
                      style: TextStyle(fontSize: 10, color: colors.inkMuted),
                    ),
                    Text(
                      active.totalDamageDealt.formatCompact(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: colors.inkPrimary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'AVG DPS · TIER $currentTier',
                      style: TextStyle(fontSize: 10, color: colors.inkMuted),
                    ),
                    Text(
                      '${active.currentAverageDps.formatCompact()}/s',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: colors.inkBody,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: colors.canvasBg,
              color: colors.inkPrimary,
            ),
            const SizedBox(height: 4),
            Text(
              'Next Bracket (${nextBracket.label}): '
              '${nextBracket.damageThreshold.formatCompact()} dmg',
              style: TextStyle(fontSize: 10.5, color: colors.inkMuted),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 40),
                foregroundColor: colors.statusDanger,
                side: BorderSide(color: colors.statusDanger, width: 1.5),
                shape: const RoundedRectangleBorder(),
              ),
              onPressed: onAbandon,
              child: const Text('ABANDON & CLAIM REWARDS'),
            ),
          ],
        ),
      );
    }

    final nextBracket = grandTrialBracketForTier(record.highestTierCleared + 1);

    return DryBrushFrame(
      backgroundColor: colors.canvasBg,
      borderColor: colors.borderControl,
      isSelected: false,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  trialId.displayName.toUpperCase(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: colors.inkPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                color: record.highestTierCleared > 0
                    ? colors.inkPrimary
                    : colors.surfaceRecessed,
                child: Text(
                  'TIER ${record.highestTierCleared}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: record.highestTierCleared > 0
                        ? colors.onInkPrimary
                        : colors.inkBody,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            trialId.subtitle,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: colors.inkBody,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            trialId.ruleSummary,
            style: TextStyle(fontSize: 11, color: colors.inkMuted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Best 60s Damage: ${record.bestDamage.formatCompact()}'
                  '  •  Next (${nextBracket.label}): ${nextBracket.damageThreshold.formatCompact()} (+${nextBracket.oracleInkReward} Ink)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.inkBody,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 42),
                backgroundColor: colors.inkPrimary,
                foregroundColor: colors.onInkPrimary,
                shape: const RoundedRectangleBorder(),
              ),
              onPressed: anyTrialActive ? null : onStart,
              child: const Text('CHALLENGE MONOLITH (60s · BACKGROUND)'),
            ),
          ),
        ],
      ),
    );
  }
}
