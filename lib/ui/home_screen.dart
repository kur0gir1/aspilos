import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/bignum.dart';
import '../domain/combat_engine.dart';
import '../domain/combat_state.dart';
import '../domain/formulas.dart';
import '../domain/path_catalog.dart';
import '../domain/path_id.dart';
import '../state/game_controller.dart';
import '../theme/aspilos_colors.dart';
import 'canvas/crit_flash_controller.dart';
import 'canvas/stickman_painter.dart';
import 'widgets/offline_summary_dialog.dart';
import 'widgets/sheets.dart';

class AspilosHomeScreen extends ConsumerStatefulWidget {
  const AspilosHomeScreen({super.key});

  @override
  ConsumerState<AspilosHomeScreen> createState() => _AspilosHomeScreenState();
}

class _AspilosHomeScreenState extends ConsumerState<AspilosHomeScreen>
    with WidgetsBindingObserver {
  StatBuyMode _buyMode = StatBuyMode.x1;
  final CritFlashController _critFlash = CritFlashController();
  int _lastObservedCritTick = -1;
  bool _critFlashActive = false;
  Timer? _critFlashClearTimer;
  bool _offlineDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(gameControllerProvider);
      if (!state.isLoaded) {
        unawaited(ref.read(gameControllerProvider.notifier).initialize());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _critFlashClearTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      ref.read(gameControllerProvider.notifier).onAppLifecycleChanged(state),
    );
  }

  void _handleCritFlash(CombatState combat, bool disableAnimations) {
    if (combat.lastCritTick <= 0 ||
        combat.lastCritTick == _lastObservedCritTick) {
      return;
    }
    _lastObservedCritTick = combat.lastCritTick;
    final permitted = _critFlash.tryTrigger(
      nowEpochMs: DateTime.now().toUtc().millisecondsSinceEpoch,
      reduceFlash: combat.reduceFlash,
      disableAnimations: disableAnimations,
    );
    if (!permitted) return;

    _critFlashClearTimer?.cancel();
    setState(() => _critFlashActive = true);
    _critFlashClearTimer = Timer(const Duration(milliseconds: 120), () {
      if (mounted) {
        setState(() => _critFlashActive = false);
      }
    });
  }

  void _maybeShowOfflineDialog(GameUiState uiState) {
    final summary = uiState.pendingOfflineSummary;
    if (summary == null || _offlineDialogOpen) return;
    _offlineDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _offlineDialogOpen = false;
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => OfflineSummaryDialog(
          result: summary,
          activePath: uiState.combat.activePath,
          onDismiss: () => Navigator.of(dialogContext).pop(),
        ),
      );
      if (mounted) {
        ref.read(gameControllerProvider.notifier).dismissOfflineSummary();
      }
      _offlineDialogOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final uiState = ref.watch(gameControllerProvider);
    final combat = uiState.combat;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    ref.listen<GameUiState>(gameControllerProvider, (previous, next) {
      _handleCritFlash(next.combat, disableAnimations);
      _maybeShowOfflineDialog(next);
    });
    _maybeShowOfflineDialog(uiState);

    final hpFraction = combat.enemyMaxHp.isZero
        ? 0.0
        : combat.enemyCurrentHp.ratioTo(combat.enemyMaxHp).clamp(0.0, 1.0);
    final dps = CombatEngine.estimateEffectiveDps(combat);
    final resonance = globalResonance(combat.masteredCount);

    return Scaffold(
      backgroundColor: colors.canvasBg,
      body: SafeArea(
        child: Column(
          children: [
            // TOP 40%: THE PROCEDURAL CANVAS
            Expanded(
              flex: 4,
              child: _CanvasSection(
                combat: combat,
                colors: colors,
                hpFraction: hpFraction,
                disableAnimations: disableAnimations,
                critFlashActive: _critFlashActive,
              ),
            ),
            Divider(height: 1, thickness: 1, color: colors.borderControl),
            // MIDDLE 20%: TELEMETRY COMBAT LOG
            Expanded(
              flex: 2,
              child: _TelemetrySection(
                combat: combat,
                colors: colors,
                dps: dps,
                resonance: resonance,
              ),
            ),
            Divider(height: 1, thickness: 1, color: colors.borderControl),
            // BOTTOM 40%: THE DOCKET (CONTROLS)
            Expanded(
              flex: 4,
              child: _DocketSection(
                combat: combat,
                colors: colors,
                buyMode: _buyMode,
                onBuyModeChanged: (mode) => setState(() => _buyMode = mode),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CanvasSection extends StatelessWidget {
  const _CanvasSection({
    required this.combat,
    required this.colors,
    required this.hpFraction,
    required this.disableAnimations,
    required this.critFlashActive,
  });

  final CombatState combat;
  final AspilosColors colors;
  final double hpFraction;
  final bool disableAnimations;
  final bool critFlashActive;

  String _formatBossTimer(double seconds) {
    final clamped = seconds.clamp(0.0, kBossTimerSeconds);
    final whole = clamped.floor();
    final tenths = ((clamped - whole) * 10).floor();
    final secStr = whole.toString().padLeft(2, '0');
    return '00:$secStr.$tenths';
  }

  @override
  Widget build(BuildContext context) {
    final activeProgress = combat.activePathProgress;
    final bossCritical =
        combat.isBossEncounter && combat.bossTimerRemaining < 5.0;
    final hpPct = (hpFraction * 100).round();

    return Semantics(
      label:
          'Combat canvas. Floor ${combat.currentFloor}, '
          '${combat.activePath.displayName} level ${activeProgress.level}. '
          '${combat.isBossEncounter ? "Boss encounter, ${combat.bossTimerRemaining.toStringAsFixed(1)} seconds left, " : ""}'
          'Enemy health $hpPct percent.',
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: CustomPaint(
              painter: StickmanPainter(
                colors: colors,
                activePathLevel: activeProgress.level,
                isBossEncounter: combat.isBossEncounter,
                enemyHpFraction: hpFraction,
                attackPhase: combat.attackAccumulator.clamp(0.0, 1.0),
                tickCount: combat.tickCount,
                disableAnimations: disableAnimations,
                critFlashActive: critFlashActive,
                visibleMasteredStrokes: combat.visibleMasteredStrokes,
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 12,
            right: 12,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'F${combat.currentFloor}  •  '
                  '${combat.isBossEncounter ? "BOSS" : "${combat.floorKills}/$kKillsPerFloor"}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                if (combat.isBossEncounter)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.canvasBg,
                      border: Border.all(
                        color: bossCritical
                            ? colors.statusDanger
                            : colors.inkPrimary,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      '${bossCritical ? "[!] " : ""}'
                      '[ ${_formatBossTimer(combat.bossTimerRemaining)} ]',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: bossCritical
                            ? colors.statusDanger
                            : colors.inkPrimary,
                      ),
                    ),
                  )
                else if (!combat.autoAdvance)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.canvasBg,
                      border: Border.all(color: colors.statusWarning),
                    ),
                    child: Text(
                      '[FARMING]',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.statusWarning,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (critFlashActive)
            Positioned(
              bottom: 8,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: colors.inkPrimary,
                child: Text(
                  '[CRIT]',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.onInkPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TelemetrySection extends StatelessWidget {
  const _TelemetrySection({
    required this.combat,
    required this.colors,
    required this.dps,
    required this.resonance,
  });

  final CombatState combat;
  final AspilosColors colors;
  final BigNum dps;
  final BigNum resonance;

  @override
  Widget build(BuildContext context) {
    final logs = combat.combatLog;
    return Container(
      color: colors.surfaceRecessed,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListView(
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(
                'DPS: ${dps.formatCompact()}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.inkPrimary,
                ),
              ),
              Text(
                'RES: ${resonance.formatCompact()}x',
                style: TextStyle(fontSize: 12, color: colors.inkBody),
              ),
              Text(
                '${combat.activePath.materialName}: '
                '${combat.activeMaterialAmount.formatCompact()}',
                style: TextStyle(fontSize: 12, color: colors.inkBody),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (logs.isEmpty)
            Text(
              'Awaiting first brush stroke...',
              style: TextStyle(fontSize: 11, color: colors.inkMuted),
            )
          else
            for (final entry in logs.reversed)
              Text(
                entry.message,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight:
                      entry.tag == LogTag.crit ||
                          entry.tag == LogTag.exec ||
                          entry.tag == LogTag.mastery
                      ? FontWeight.w700
                      : FontWeight.w400,
                  color: switch (entry.tag) {
                    LogTag.warning => colors.statusDanger,
                    LogTag.mastery => colors.statusSuccess,
                    LogTag.crit || LogTag.exec => colors.inkPrimary,
                    _ => colors.inkBody,
                  },
                ),
              ),
        ],
      ),
    );
  }
}

class _DocketSection extends ConsumerWidget {
  const _DocketSection({
    required this.combat,
    required this.colors,
    required this.buyMode,
    required this.onBuyModeChanged,
  });

  final CombatState combat;
  final AspilosColors colors;
  final StatBuyMode buyMode;
  final ValueChanged<StatBuyMode> onBuyModeChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(gameControllerProvider.notifier);
    final activePath = combat.activePath;
    final spec = kPathCatalog[activePath]!;
    final progress = combat.activePathProgress;

    final double expFraction;
    if (progress.isMastered || progress.level >= kMaxPathLevel) {
      expFraction = 1.0;
    } else {
      final req = pathExpRequired(progress.level);
      expFraction = progress.exp.ratioTo(req).clamp(0.0, 1.0);
    }

    final bulk = CombatEngine.computeStatBulkBuy(
      currentStatLevel: progress.statLevel,
      availableMaterial: combat.activeMaterialAmount,
      costMultiplier: combat.costMultiplier,
      mode: buyMode,
    );
    final nextSingleCost = CombatEngine.nextStatCost(combat);
    final canAfford = bulk.levels > 0;
    final displayCost = canAfford ? bulk.totalCost : nextSingleCost;
    final showRetryBoss =
        !combat.autoAdvance && isBossFloor(combat.currentFloor + 1);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Active Path Level Bar
          Row(
            children: [
              Expanded(
                child: Text(
                  '${activePath.displayName.toUpperCase()}  '
                  '[ Lv. ${progress.level} / $kMaxPathLevel ]',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
              ),
              if (progress.isMastered)
                Text(
                  '[MASTERED]',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.statusSuccess,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            label:
                '${activePath.displayName} experience ${(expFraction * 100).round()} percent',
            child: LinearProgressIndicator(
              value: expFraction,
              minHeight: 8,
              backgroundColor: colors.surfaceRecessed,
              valueColor: AlwaysStoppedAnimation<Color>(colors.inkPrimary),
            ),
          ),
          const SizedBox(height: 10),

          // Stat Buy Mode Selector + Primary Stat Upgrade Button
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final mode in StatBuyMode.values)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    backgroundColor: buyMode == mode
                        ? colors.inkPrimary
                        : colors.canvasBg,
                    foregroundColor: buyMode == mode
                        ? colors.onInkPrimary
                        : colors.inkPrimary,
                    side: BorderSide(color: colors.inkPrimary, width: 1.5),
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () => onBuyModeChanged(mode),
                  child: Text(switch (mode) {
                    StatBuyMode.x1 => '1x',
                    StatBuyMode.x10 => '10x',
                    StatBuyMode.max => 'MAX',
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Semantics(
            button: true,
            enabled: canAfford,
            label:
                'Upgrade ${spec.statName} to level '
                '${progress.statLevel + (canAfford ? bulk.levels : 1)}. '
                'Cost: ${displayCost.formatCompact()} ${activePath.materialName}. '
                '${canAfford ? "Affordable" : "Insufficient materials"}.',
            child: canAfford
                ? FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: colors.inkPrimary,
                      foregroundColor: colors.onInkPrimary,
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: () {
                      if (combat.hapticsEnabled) {
                        HapticFeedback.lightImpact();
                      }
                      controller.upgradeActiveStat(buyMode);
                    },
                    child: Text(
                      'UPGRADE ${spec.statName.toUpperCase()} '
                      '(+${bulk.levels}) — ${displayCost.formatCompact()} '
                      '${activePath.materialName}',
                    ),
                  )
                : OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: colors.inkBody,
                      disabledForegroundColor: colors.inkMuted,
                      side: BorderSide(color: colors.borderControl, width: 1.5),
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: null,
                    child: Text(
                      'NEED ${displayCost.formatCompact()} '
                      '${activePath.materialName.toUpperCase()} '
                      '(${spec.statName} Lv.${progress.statLevel})',
                    ),
                  ),
          ),
          const SizedBox(height: 8),

          // Floor Controls (Auto-Advance / Farm Lock + Retry Boss)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: combat.autoAdvance
                      ? colors.inkPrimary
                      : colors.statusWarning,
                  side: BorderSide(
                    color: combat.autoAdvance
                        ? colors.borderControl
                        : colors.statusWarning,
                    width: 1.5,
                  ),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: () {
                  if (combat.hapticsEnabled) {
                    HapticFeedback.selectionClick();
                  }
                  controller.toggleAutoAdvance();
                },
                icon: Icon(
                  combat.autoAdvance ? Icons.fast_forward : Icons.lock,
                  size: 16,
                ),
                label: Text(
                  combat.autoAdvance ? 'AUTO-ADVANCE' : 'FARMING FLOOR',
                ),
              ),
              if (showRetryBoss)
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: colors.inkPrimary,
                    foregroundColor: colors.onInkPrimary,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () {
                    if (combat.hapticsEnabled) {
                      HapticFeedback.lightImpact();
                    }
                    controller.retryBoss();
                  },
                  child: Text('RETRY BOSS F${combat.currentFloor + 1}'),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Discipline Socket Tray (5 slots: F100..F500)
          Text(
            'DISCIPLINE SOCKETS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < kSocketUnlockFloors.length; i++)
                _SocketChip(
                  socketIndex: i,
                  unlockFloor: kSocketUnlockFloors[i],
                  unlocked: isSocketUnlocked(i, combat.highestFloor),
                  equipped: combat.sockets[i],
                  colors: colors,
                  onTap: () => showSocketPickerSheet(context, i),
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Bottom Navigation Actions (Paths / Wardrobe / Settings)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.inkPrimary,
                  side: BorderSide(color: colors.inkPrimary, width: 1.5),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: () => showPathsLedgerSheet(context),
                icon: const Icon(Icons.menu_book, size: 16),
                label: const Text('PATHS'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.inkPrimary,
                  side: BorderSide(color: colors.inkPrimary, width: 1.5),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: () => showWardrobeSheet(context),
                icon: const Icon(Icons.brush, size: 16),
                label: const Text('WARDROBE'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: colors.inkPrimary,
                  side: BorderSide(color: colors.inkPrimary, width: 1.5),
                  shape: const RoundedRectangleBorder(),
                ),
                onPressed: () => showSettingsSheet(context),
                icon: const Icon(Icons.tune, size: 16),
                label: const Text('SETTINGS'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocketChip extends StatelessWidget {
  const _SocketChip({
    required this.socketIndex,
    required this.unlockFloor,
    required this.unlocked,
    required this.equipped,
    required this.colors,
    required this.onTap,
  });

  final int socketIndex;
  final int unlockFloor;
  final bool unlocked;
  final PathId? equipped;
  final AspilosColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final semanticLabel = !unlocked
        ? 'Socket ${socketIndex + 1}, locked until Floor $unlockFloor'
        : (equipped == null
              ? 'Socket ${socketIndex + 1}, empty, double tap to equip'
              : 'Socket ${socketIndex + 1}, equipped with '
                    '${kPathCatalog[equipped!]!.ultimateName}');

    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 68, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: equipped != null
                ? colors.inkPrimary
                : (unlocked ? colors.canvasBg : colors.surfaceRecessed),
            border: Border.all(
              color: equipped != null
                  ? colors.inkPrimary
                  : colors.borderControl,
              width: equipped != null ? 2 : 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!unlocked) ...[
                Icon(Icons.lock_outline, size: 14, color: colors.inkMuted),
                const SizedBox(width: 4),
                Text(
                  'F$unlockFloor',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
              ] else if (equipped == null) ...[
                Text(
                  'EMPTY',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkBody,
                  ),
                ),
              ] else ...[
                Text(
                  equipped!.displayName.substring(0, 3).toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.onInkPrimary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
