import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/ota_update_service.dart';
import '../domain/artifact.dart';
import '../domain/bignum.dart';
import '../domain/combat_engine.dart';
import '../domain/combat_state.dart';
import '../domain/formulas.dart';
import '../domain/offline_projection.dart';
import '../state/game_controller.dart';
import '../theme/aspilos_colors.dart';
import 'canvas/combat_animation_state.dart';
import 'canvas/crit_flash_controller.dart';
import 'canvas/stickman_painter.dart';
import 'widgets/brush_frame.dart';
import 'widgets/brush_icons.dart';
import 'widgets/hanko_stamp.dart';
import 'widgets/offline_summary_dialog.dart';
import 'widgets/sheets.dart';
import 'widgets/tutorial_overlay.dart';
import 'windows/equipment_window.dart';
import 'windows/grand_trials_window.dart';
import 'windows/paths_window.dart';
import 'windows/scribe_profile_window.dart';
import 'windows/sockets_window.dart';
import 'windows/stats_window.dart';
import 'windows/summon_window.dart';
import 'windows/upgrades_window.dart';
import 'windows/wardrobe_window.dart';

class AspilosHomeScreen extends ConsumerStatefulWidget {
  const AspilosHomeScreen({super.key});

  @override
  ConsumerState<AspilosHomeScreen> createState() => _AspilosHomeScreenState();
}

class _AspilosHomeScreenState extends ConsumerState<AspilosHomeScreen>
    with WidgetsBindingObserver {
  int _selectedWindow = 0;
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
      unawaited(ref.read(otaUpdateServiceProvider).checkAndDownloadPatch());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(
      ref.read(gameControllerProvider.notifier).onAppLifecycleChanged(state),
    );
  }

  void _maybeShowOfflineDialog(OfflineProjectionResult? summary) {
    if (summary == null || _offlineDialogOpen) return;
    _offlineDialogOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _offlineDialogOpen = false;
        return;
      }
      final activePath = ref.read(gameControllerProvider).combat.activePath;
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => OfflineSummaryDialog(
          result: summary,
          activePath: activePath,
          onDismiss: () => Navigator.of(dialogContext).pop(),
        ),
      );
      if (mounted) {
        ref.read(gameControllerProvider.notifier).dismissOfflineSummary();
      }
      _offlineDialogOpen = false;
    });
  }

  Widget _buildActiveWindow() {
    return RepaintBoundary(
      child: IndexedStack(
        index: _selectedWindow,
        children: const [
          UpgradesWindow(),
          EquipmentWindow(),
          SocketsWindow(),
          PathsWindow(),
          WardrobeWindow(),
          StatsWindow(),
          SummonWindow(),
          GrandTrialsWindow(),
          ScribeProfileWindow(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final tutorialCompleted = ref.watch(
      gameControllerProvider.select((s) => s.combat.tutorialCompleted),
    );

    ref.listen<OfflineProjectionResult?>(
      gameControllerProvider.select((s) => s.pendingOfflineSummary),
      (previous, next) => _maybeShowOfflineDialog(next),
    );
    _maybeShowOfflineDialog(
      ref.read(gameControllerProvider).pendingOfflineSummary,
    );

    return Scaffold(
      backgroundColor: colors.canvasBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // 1. TOP CURRENCY & SETTINGS BAR
                _TopCurrencyBar(
                  colors: colors,
                  onOpenSettings: () => showSettingsSheet(context),
                ),
                Divider(height: 1, thickness: 1, color: colors.dividerSubtle),

                // 1b. TOP IDENTITY & COSMETICS NAV BAR (Profile, Wardrobe, Summon, Stats)
                _TopMetaNavBar(
                  selectedIndex: _selectedWindow,
                  onSelect: (idx) => setState(() => _selectedWindow = idx),
                ),
                Divider(height: 1, thickness: 1, color: colors.borderControl),

                // 2. UPPER COMBAT ARENA (Floating Damage, Red Death Flash/Fade, Per-Class VFX)
                const Expanded(
                  flex: 4,
                  child: RepaintBoundary(child: _CombatArenaHost()),
                ),

                if (!tutorialCompleted)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: constraints.maxHeight * 0.42,
                    ),
                    child: SingleChildScrollView(
                      child: TutorialOverlay(
                        onNavigateWindow: (idx) =>
                            setState(() => _selectedWindow = idx),
                      ),
                    ),
                  ),

                Divider(height: 1, thickness: 1, color: colors.borderControl),

                // 3. LOWER SEGREGATED GAME WINDOW
                Expanded(flex: 5, child: _buildActiveWindow()),

                Divider(height: 1, thickness: 1, color: colors.borderControl),

                // 4. COMPACT 5-TAB BOTTOM NAVIGATION BAR (4 CORE + MORE SHEET)
                _BottomNavBar(
                  selectedIndex: _selectedWindow,
                  onSelect: (idx) => setState(() => _selectedWindow = idx),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CombatArenaHost extends ConsumerStatefulWidget {
  const _CombatArenaHost();

  @override
  ConsumerState<_CombatArenaHost> createState() => _CombatArenaHostState();
}

class _CombatArenaHostState extends ConsumerState<_CombatArenaHost>
    with SingleTickerProviderStateMixin {
  final CritFlashController _critFlash = CritFlashController();
  final CombatAnimationState _animState = CombatAnimationState();
  late final Ticker _ticker;
  Duration _lastTickerElapsed = Duration.zero;
  double _latestEnemyHpFraction = 1.0;
  int _lastObservedCritTick = -1;
  bool _critFlashActive = false;
  Timer? _critFlashClearTimer;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onVisualTick);
  }

  void _onVisualTick(Duration elapsed) {
    final dt = _lastTickerElapsed == Duration.zero
        ? 1.0 / 60.0
        : (elapsed - _lastTickerElapsed).inMicroseconds / 1e6;
    _lastTickerElapsed = elapsed;
    _animState.step(dt, targetEnemyHpFraction: _latestEnemyHpFraction);
    if (!_animState.hasActiveMotion(_latestEnemyHpFraction) &&
        _ticker.isActive) {
      _ticker.stop();
      _lastTickerElapsed = Duration.zero;
    }
  }

  String _bossForecast(CombatState combat) {
    final seconds = CombatEngine.nextBossSeconds(combat);
    if (seconds > 999) return 'UPGRADE';
    return '~${seconds.toStringAsFixed(1)}s / ${combat.statSummary.bossTimerSeconds.round()}s';
  }

  void _syncTickerState(bool disableAnimations) {
    if (disableAnimations) {
      if (_ticker.isActive) {
        _ticker.stop();
        _lastTickerElapsed = Duration.zero;
        _animState.reset();
      }
    } else if (_animState.hasActiveMotion(_latestEnemyHpFraction) &&
        !_ticker.isActive) {
      _lastTickerElapsed = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _animState.dispose();
    _critFlashClearTimer?.cancel();
    super.dispose();
  }

  void _handleCombatUpdate(
    CombatState? previous,
    CombatState next,
    bool disableAnimations,
  ) {
    final nextHp = next.enemyMaxHp.isZero
        ? 0.0
        : next.enemyCurrentHp.ratioTo(next.enemyMaxHp).clamp(0.0, 1.0);
    _latestEnemyHpFraction = nextHp;
    _animState.syncEnemyHp(nextHp);

    _handleCritFlash(next, disableAnimations);
    if (previous != null &&
        previous.isBossEncounter &&
        next.currentFloor == previous.currentFloor + 1) {
      if (next.hapticsEnabled) unawaited(HapticFeedback.heavyImpact());
      if (next.journal.sound) {
        unawaited(SystemSound.play(SystemSoundType.click));
      }
    }

    if (disableAnimations || previous == null) return;

    final isNewCrit =
        next.lastCritTick > 0 && next.lastCritTick != previous.lastCritTick;
    final accumulatorWrapped =
        next.attackAccumulator < previous.attackAccumulator - 0.15;
    final shakeSpiked =
        next.hitShakeIntensity > previous.hitShakeIntensity + 0.05;
    final damageAdded =
        next.floatingDamages.isNotEmpty &&
        (previous.floatingDamages.isEmpty ||
            !identical(
              next.floatingDamages.last,
              previous.floatingDamages.last,
            ));

    if (isNewCrit || accumulatorWrapped || shakeSpiked || damageAdded) {
      _animState.triggerAttack(
        isCrit: isNewCrit,
        currentEnemyHpFraction: nextHp,
      );
      if (!_ticker.isActive) {
        _lastTickerElapsed = Duration.zero;
        _ticker.start();
      }
    }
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

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    _syncTickerState(disableAnimations);

    ref.listen<CombatState>(
      gameControllerProvider.select((s) => s.combat),
      (previous, next) =>
          _handleCombatUpdate(previous, next, disableAnimations),
    );

    final hpFraction = combat.enemyMaxHp.isZero
        ? 0.0
        : combat.enemyCurrentHp.ratioTo(combat.enemyMaxHp).clamp(0.0, 1.0);
    _latestEnemyHpFraction = hpFraction;
    final bossLimit = combat.statSummary.bossTimerSeconds;
    final showRetryBoss = CombatEngine.canRetryNextBoss(combat);
    final retryQueued = ref.watch(
      gameControllerProvider.select((s) => s.retryWhenReady),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        _CanvasSection(
          combat: combat,
          colors: colors,
          hpFraction: hpFraction,
          bossLimit: bossLimit,
          disableAnimations: disableAnimations,
          critFlashActive: _critFlashActive,
          animationState: _animState,
        ),
        Positioned(
          bottom: 6,
          left: 8,
          right: 54,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (combat.isInGrandTrial)
                BrushButton(
                  label:
                      'TRIAL ${combat.activeGrandTrial!.timeRemaining.toStringAsFixed(1)}s · '
                      '${combat.activeGrandTrial!.totalDamageDealt.formatCompact()} DMG',
                  icon: BrushIconType.boss,
                  isPrimary: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  enableHaptics: combat.hapticsEnabled,
                  onPressed: controller.abandonGrandTrial,
                )
              else ...[
                BrushButton(
                  label: combat.autoAdvance ? 'AUTO' : 'FARMING',
                  icon: combat.autoAdvance
                      ? BrushIconType.play
                      : BrushIconType.lock,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  enableHaptics: combat.hapticsEnabled,
                  onPressed: controller.toggleAutoAdvance,
                ),
                if (showRetryBoss)
                  BrushButton(
                    label:
                        'BOSS F${combat.currentFloor + 1} · ${_bossForecast(combat)}',
                    icon: BrushIconType.boss,
                    isPrimary: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    enableHaptics: combat.hapticsEnabled,
                    onPressed: controller.retryBoss,
                  ),
                if (showRetryBoss)
                  BrushButton(
                    label: retryQueued ? 'CANCEL RETRY' : 'RETRY WHEN READY',
                    onPressed: controller.toggleReadyRetry,
                    enableHaptics: combat.hapticsEnabled,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                  ),
              ],
            ],
          ),
        ),
        // Authentic vermilion Inscription Hanko watermark in bottom-right parchment corner
        Positioned(
          bottom: 6,
          right: 8,
          child: IgnorePointer(
            child: HankoStamp(
              radical: combat.scribeProfile.hankoRadical,
              size: 38,
              opacity: 0.85,
            ),
          ),
        ),
      ],
    );
  }
}

class _TopCurrencyBar extends ConsumerWidget {
  const _TopCurrencyBar({required this.colors, required this.onOpenSettings});

  final AspilosColors colors;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (
      gold,
      activeMaterialAmount,
      inkDust,
      bossSeals,
      reforgeStones,
      _,
      _,
      activePath,
    ) = ref.watch(
      gameControllerProvider.select(
        (s) => (
          s.combat.gold,
          s.combat.activeMaterialAmount,
          s.combat.inkDust,
          s.combat.bossSeals,
          s.combat.reforgeStones,
          s.combat.currentFloor,
          s.combat.isBossEncounter,
          s.combat.activePath,
        ),
      ),
    );

    return Container(
      color: colors.surfaceRecessed,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 5,
              runSpacing: 4,
              children: [
                _CurrencyChip(
                  icon: BrushIconType.gold,
                  tag: 'G',
                  value: gold.formatCompact(),
                  semanticLabel: 'Gold ${gold.formatCompact()}',
                  colors: colors,
                ),
                _CurrencyChip(
                  icon: BrushIconType.material,
                  tag: 'MAT',
                  value: activeMaterialAmount.formatCompact(),
                  semanticLabel:
                      '${activePath.materialName} ${activeMaterialAmount.formatCompact()}',
                  colors: colors,
                ),
                _CurrencyChip(
                  icon: BrushIconType.dust,
                  tag: 'DUST',
                  value: inkDust.formatCompact(),
                  semanticLabel: 'Ink Dust ${inkDust.formatCompact()}',
                  colors: colors,
                ),
                _CurrencyChip(
                  icon: BrushIconType.seal,
                  tag: 'SEAL',
                  value: BigNum.fromInt(bossSeals).formatCompact(),
                  semanticLabel:
                      'Boss Seals ${BigNum.fromInt(bossSeals).formatCompact()}',
                  colors: colors,
                ),
                _CurrencyChip(
                  icon: BrushIconType.reforge,
                  tag: 'RFG',
                  value: BigNum.fromInt(reforgeStones).formatCompact(),
                  semanticLabel:
                      'Reforge Stones ${BigNum.fromInt(reforgeStones).formatCompact()}',
                  colors: colors,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Settings',
            child: Tooltip(
              message: 'Settings',
              child: BrushButton(
                label: '',
                semanticLabel: 'Settings',
                icon: BrushIconType.settings,
                padding: const EdgeInsets.all(10),
                onPressed: onOpenSettings,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.icon,
    required this.tag,
    required this.value,
    required this.semanticLabel,
    required this.colors,
  });

  final BrushIconType icon;
  final String tag;
  final String value;
  final String semanticLabel;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: DryBrushFrame(
        backgroundColor: colors.canvasBg,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrushIcon(type: icon, size: 13, color: colors.inkPrimary),
            const SizedBox(width: 3),
            Text(
              '$tag $value',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: colors.inkPrimary,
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
    required this.bossLimit,
    required this.disableAnimations,
    required this.critFlashActive,
    required this.animationState,
  });

  final CombatState combat;
  final AspilosColors colors;
  final double hpFraction;
  final double bossLimit;
  final bool disableAnimations;
  final bool critFlashActive;
  final CombatAnimationState animationState;

  String _formatBossTimer(double seconds) {
    final clamped = seconds.clamp(0.0, bossLimit);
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
          'Combat arena. Floor ${combat.currentFloor}, '
          '${combat.activePath.displayName} level ${activeProgress.level}. '
          '${combat.isBossEncounter ? "Boss encounter, ${combat.bossTimerRemaining.toStringAsFixed(1)} seconds left, " : ""}'
          'Enemy health $hpPct percent.',
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(
                isComplex: true,
                willChange: true,
                painter: StickmanPainter(
                  colors: colors,
                  activePathLevel: activeProgress.level,
                  isBossEncounter:
                      combat.defeatedBoss ||
                      (combat.isBossEncounter &&
                          combat.enemyDeathProgress == 0),
                  elite: combat.isElite,
                  rare: combat.isRareElite,
                  enemyHpFraction: hpFraction,
                  attackPhase: combat.attackAccumulator.clamp(0.0, 1.0),
                  tickCount: combat.tickCount,
                  disableAnimations: disableAnimations,
                  critFlashActive: critFlashActive,
                  visibleMasteredStrokes: combat.visibleMasteredStrokes,
                  activePath: combat.activePath,
                  enemyDeathProgress: combat.enemyDeathProgress,
                  floatingDamages: combat.floatingDamages,
                  hitShakeIntensity: combat.hitShakeIntensity,
                  lastTriggeredUltimate: combat.lastTriggeredUltimate,
                  lastUltimateTick: combat.lastUltimateTick,
                  floor: combat.currentFloor,
                  enemyVariant: combat.currentFloor * 3 + combat.floorKills,
                  animationState: animationState,
                  inkTension: combat.inkTension,
                  isOverResonant:
                      combat.isOverResonant &&
                      !combat.reduceFlash &&
                      !disableAnimations,
                  socketedVocations: combat.equippedUltimates,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 10,
            right: 10,
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'F${combat.currentFloor} • '
                  '${combat.isBossEncounter
                      ? "BOSS"
                      : combat.isRareElite
                      ? "GILDED · 8× GOLD"
                      : combat.isElite
                      ? "ELITE · 3× GOLD"
                      : "${combat.floorKills}/$kKillsPerFloor"} '
                  '• ${combat.scribeProfile.characterLevelLabel} Lv.${combat.characterLevel} • '
                  '${combat.activePath.displayName.toUpperCase()} Lv.${activeProgress.level}',
                  style: TextStyle(
                    fontSize: 12,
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
                        fontSize: 12,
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
          Positioned(
            top: 32,
            right: 10,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ListenableBuilder(
                  listenable: animationState,
                  builder: (context, _) {
                    final combo = animationState.comboCount;
                    if (combo < 2) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.inkPrimary,
                        border: Border.all(
                          color: colors.pathColorFor(combat.activePath),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '${combo}x COMBO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colors.onInkPrimary,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          Positioned(
            top: 32,
            left: 10,
            child: IgnorePointer(
              child: _ActiveSkillCooldownPill(combat: combat, colors: colors),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveSkillCooldownPill extends StatelessWidget {
  const _ActiveSkillCooldownPill({required this.combat, required this.colors});

  final CombatState combat;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    final info = CombatEngine.activeBurstSkillInfo(combat);
    if (info == null) return const SizedBox.shrink();
    final isReady = info.remainingSeconds <= 0.05;
    // Bar fills full when triggered and recedes down to 0 until refreshed.
    final remainingFraction = info.totalCooldownSeconds <= 0.0 || isReady
        ? 0.0
        : (info.remainingSeconds / info.totalCooldownSeconds).clamp(0.0, 1.0);
    final pathColor = colors.pathColorFor(combat.activePath);

    return Container(
      constraints: const BoxConstraints(minWidth: 128, maxWidth: 210),
      decoration: BoxDecoration(
        color: colors.canvasBg.withValues(alpha: 0.92),
        border: Border.all(
          color: isReady ? pathColor : colors.borderControl,
          width: isReady ? 1.5 : 1.0,
        ),
      ),
      child: Stack(
        children: [
          if (remainingFraction > 0.0)
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: remainingFraction,
                child: ColoredBox(color: pathColor.withValues(alpha: 0.24)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    info.name.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: isReady ? pathColor : colors.inkPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isReady
                      ? 'READY'
                      : '${info.remainingSeconds.toStringAsFixed(1)}s',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: isReady ? colors.statusSuccess : colors.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends ConsumerWidget {
  const _BottomNavBar({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<(int windowIndex, String label, BrushIconType icon)>
  _primaryTabs = <(int, String, BrushIconType)>[
    (0, 'UPGRADES', BrushIconType.upgrade),
    (3, 'PATHS', BrushIconType.paths),
    (1, 'GEAR', BrushIconType.artifact),
    (2, 'SOCKETS', BrushIconType.socket),
    (7, 'TRIALS', BrushIconType.boss),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final hasUnequippedGear = ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        final equipped = c.equippedArtifacts;
        if (equipped.length >= ArtifactSlot.values.length) return false;
        return c.artifactBag.any(
          (item) =>
              item.setPath == c.activePath && !equipped.containsKey(item.slot),
        );
      }),
    );

    return Container(
      color: colors.surfaceRecessed,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: Row(
        children: [
          for (var i = 0; i < _primaryTabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: _CompactNavTab(
                label: _primaryTabs[i].$2,
                icon: _primaryTabs[i].$3,
                isSelected: selectedIndex == _primaryTabs[i].$1,
                showBadge: _primaryTabs[i].$1 == 1 && hasUnequippedGear,
                onTap: () => onSelect(_primaryTabs[i].$1),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TopMetaNavBar extends ConsumerWidget {
  const _TopMetaNavBar({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<(int windowIndex, String label, BrushIconType icon)>
  _metaTabs = <(int, String, BrushIconType)>[
    (8, 'PROFILE', BrushIconType.seal),
    (4, 'WARDROBE', BrushIconType.wardrobe),
    (6, 'SUMMON', BrushIconType.scroll),
    (5, 'STATS', BrushIconType.stats),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final scribe = ref.watch(
      gameControllerProvider.select((s) => s.combat.scribeProfile),
    );

    return Container(
      color: colors.canvasBg,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        children: [
          for (var i = 0; i < _metaTabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                button: true,
                selected: selectedIndex == _metaTabs[i].$1,
                label: _metaTabs[i].$2,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onSelect(_metaTabs[i].$1),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selectedIndex == _metaTabs[i].$1
                              ? colors.inkPrimary
                              : colors.surfaceRecessed,
                          border: Border.all(
                            color: selectedIndex == _metaTabs[i].$1
                                ? colors.inkPrimary
                                : colors.borderControl,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BrushIcon(
                              type: _metaTabs[i].$3,
                              size: 13,
                              color: selectedIndex == _metaTabs[i].$1
                                  ? colors.onInkPrimary
                                  : colors.inkPrimary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _metaTabs[i].$1 == 8
                                      ? '${scribe.hankoRadical} PROFILE'
                                      : _metaTabs[i].$2,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                    color: selectedIndex == _metaTabs[i].$1
                                        ? colors.onInkPrimary
                                        : colors.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompactNavTab extends StatelessWidget {
  const _CompactNavTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.showBadge = false,
  });

  final String label;
  final BrushIconType icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final fg = isSelected ? colors.onInkPrimary : colors.inkPrimary;
    final bg = isSelected ? colors.inkPrimary : colors.canvasBg;

    return Semantics(
      button: true,
      selected: isSelected,
      label: showBadge ? '$label, new items available' : label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                DryBrushFrame(
                  backgroundColor: bg,
                  borderColor: isSelected
                      ? colors.inkPrimary
                      : colors.borderControl,
                  isSelected: isSelected,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BrushIcon(type: icon, size: 16, color: fg),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                            color: fg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showBadge)
                  Positioned(
                    top: 5,
                    right: 6,
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: colors.statusDanger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
