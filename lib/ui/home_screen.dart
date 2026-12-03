import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/ota_update_service.dart';
import '../domain/combat_state.dart';
import '../domain/formulas.dart';
import '../domain/offline_projection.dart';
import '../state/game_controller.dart';
import '../theme/aspilos_colors.dart';
import 'canvas/crit_flash_controller.dart';
import 'canvas/stickman_painter.dart';
import 'widgets/brush_frame.dart';
import 'widgets/brush_icons.dart';
import 'widgets/offline_summary_dialog.dart';
import 'widgets/sheets.dart';
import 'widgets/tutorial_overlay.dart';
import 'windows/equipment_window.dart';
import 'windows/paths_window.dart';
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

                // 4. BOTTOM 6-ICON WINDOW NAVIGATION BAR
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

class _CombatArenaHostState extends ConsumerState<_CombatArenaHost> {
  final CritFlashController _critFlash = CritFlashController();
  int _lastObservedCritTick = -1;
  bool _critFlashActive = false;
  Timer? _critFlashClearTimer;

  @override
  void dispose() {
    _critFlashClearTimer?.cancel();
    super.dispose();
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

    ref.listen<CombatState>(
      gameControllerProvider.select((s) => s.combat),
      (previous, next) => _handleCritFlash(next, disableAnimations),
    );

    final hpFraction = combat.enemyMaxHp.isZero
        ? 0.0
        : combat.enemyCurrentHp.ratioTo(combat.enemyMaxHp).clamp(0.0, 1.0);
    final bossLimit = combat.statSummary.bossTimerSeconds;
    final showRetryBoss =
        !combat.autoAdvance &&
        isBossFloor(combat.currentFloor + 1) &&
        combat.highestFloor >= combat.currentFloor + 1;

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
        ),
        Positioned(
          bottom: 6,
          left: 8,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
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
                  label: 'BOSS F${combat.currentFloor + 1}',
                  icon: BrushIconType.boss,
                  isPrimary: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  enableHaptics: combat.hapticsEnabled,
                  onPressed: controller.retryBoss,
                ),
            ],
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _CurrencyChip(
                    icon: BrushIconType.gold,
                    value: gold.formatCompact(),
                    semanticLabel: 'Gold ${gold.formatCompact()}',
                    colors: colors,
                  ),
                  const SizedBox(width: 6),
                  _CurrencyChip(
                    icon: BrushIconType.material,
                    value: activeMaterialAmount.formatCompact(),
                    semanticLabel:
                        '${activePath.materialName} ${activeMaterialAmount.formatCompact()}',
                    colors: colors,
                  ),
                  const SizedBox(width: 6),
                  _CurrencyChip(
                    icon: BrushIconType.dust,
                    value: inkDust.formatCompact(),
                    semanticLabel: 'Ink Dust ${inkDust.formatCompact()}',
                    colors: colors,
                  ),
                  const SizedBox(width: 6),
                  _CurrencyChip(
                    icon: BrushIconType.seal,
                    value: '$bossSeals',
                    semanticLabel: 'Boss Seals $bossSeals',
                    colors: colors,
                  ),
                  const SizedBox(width: 6),
                  _CurrencyChip(
                    icon: BrushIconType.reforge,
                    value: '$reforgeStones',
                    semanticLabel: 'Reforge Stones $reforgeStones',
                    colors: colors,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: 'Settings',
            child: Tooltip(
              message: 'Settings',
              child: BrushButton(
                label: '',
                semanticLabel: 'Settings',
                icon: BrushIconType.settings,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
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
    required this.value,
    required this.semanticLabel,
    required this.colors,
  });

  final BrushIconType icon;
  final String value;
  final String semanticLabel;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: DryBrushFrame(
        backgroundColor: colors.canvasBg,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrushIcon(type: icon, size: 14, color: colors.inkPrimary),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 11,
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
  });

  final CombatState combat;
  final AspilosColors colors;
  final double hpFraction;
  final double bossLimit;
  final bool disableAnimations;
  final bool critFlashActive;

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
                  isBossEncounter: combat.isBossEncounter,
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
                  '${combat.isBossEncounter ? "BOSS" : "${combat.floorKills}/$kKillsPerFloor"} '
                  '• CHAR Lv.${combat.characterLevel} • '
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

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({required this.selectedIndex, required this.onSelect});

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const List<(String label, BrushIconType icon)> _tabs =
      <(String, BrushIconType)>[
        ('UPGRADES', BrushIconType.upgrade),
        ('GEAR', BrushIconType.artifact),
        ('SOCKETS', BrushIconType.socket),
        ('PATHS', BrushIconType.paths),
        ('WARDROBE', BrushIconType.wardrobe),
        ('STATS', BrushIconType.stats),
        ('SUMMON', BrushIconType.scroll),
      ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    return Container(
      color: colors.surfaceRecessed,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (var i = 0; i < _tabs.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              BrushButton(
                label: _tabs[i].$1,
                icon: _tabs[i].$2,
                isPrimary: selectedIndex == i,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                onPressed: () => onSelect(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
