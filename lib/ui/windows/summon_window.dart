import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/bignum.dart';
import '../../domain/gacha.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 7: Dual-banner Gacha (`Mythic Altar` & `Relic Forge`) + 1,000-Pull Milestones.
class SummonWindow extends ConsumerStatefulWidget {
  const SummonWindow({super.key});

  @override
  ConsumerState<SummonWindow> createState() => _SummonWindowState();
}

class _SummonWindowState extends ConsumerState<SummonWindow> {
  GachaBannerId _selectedBanner = GachaBannerId.mythClass;

  void _triggerPull(int count) {
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final result = switch (_selectedBanner) {
      GachaBannerId.mythClass => controller.pullMythBanner(count),
      GachaBannerId.standardClass => controller.pullStandardBanner(count),
      GachaBannerId.artifactSummon => controller.pullArtifactBanner(count),
    };
    if (result == null) return;
    if (combat.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) => _SummonRevealDialog(
        result: result,
        reduceFlash:
            combat.reduceFlash || MediaQuery.of(context).disableAnimations,
        onClose: () => Navigator.of(dialogCtx).pop(),
      ),
    );
  }

  void _showRatesDialog(BuildContext context, AspilosColors colors) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => Dialog(
        backgroundColor: colors.canvasBg,
        child: DryBrushFrame(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'SUMMON RATES & PITY',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.inkPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Soft Pity starts at pull $kGachaSoftPityStart (+6.5% / pull).\n'
                '• Hard Pity guarantees top tier at pull $kGachaHardPity.\n'
                '• Mythic Altar (100 Ink): 2% base Class rate. 50/50 between Myth '
                'Legends and 12 Standard Classes. Losing 50/50 guarantees a Myth '
                'Legend on the next Class hit. Dupes upgrade Ink Imprints I0 → I6.\n'
                '• Standard Scroll (50 Ink): Pulls exclusively from the 12 Standard '
                'Paths to level Standard Ink Imprints I0 → I6.\n'
                '• Relic Forge (25 Shards): Drops Active Path artifacts gated by '
                'Highest Floor. 10x guarantees at least 1 top-2 unlocked rarity.\n'
                '• Oracle Ink: +1 per mob kill, +10 per boss kill.\n'
                '• Relic Shards: +(tier+1) on drop, +2×(tier+1) on salvage.',
                style: TextStyle(fontSize: 11, color: colors.inkBody),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: BrushButton(
                  label: 'CLOSE',
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.oracleInk,
          c.relicShards,
          c.highestFloor,
          c.activePath,
          c.claimedPullMilestonesMask,
          c.gachaBanners,
          c.hapticsEnabled,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    final isMyth = _selectedBanner == GachaBannerId.mythClass;
    final isStandard = _selectedBanner == GachaBannerId.standardClass;
    final isRelic = _selectedBanner == GachaBannerId.artifactSummon;
    final bannerState =
        combat.gachaBanners[_selectedBanner] ??
        GachaBannerState(bannerId: _selectedBanner);

    final singleCost = isMyth
        ? kMythPullCost
        : (isStandard ? kStandardPullCost : kArtifactPullCost);
    final tenCost = isMyth
        ? kMythTenPullCost
        : (isStandard ? kStandardTenPullCost : kArtifactTenPullCost);
    final balance = isRelic ? combat.relicShards : combat.oracleInk;
    final currencyLabel = isRelic ? 'RELIC SHARDS' : 'ORACLE INK';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Currency Strip
          Row(
            children: [
              Expanded(
                child: DryBrushFrame(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'ORACLE INK',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: colors.inkMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        BigNum.fromInt(combat.oracleInk).formatCompact(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DryBrushFrame(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'RELIC SHARDS',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: colors.inkMuted,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        BigNum.fromInt(combat.relicShards).formatCompact(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Banner Switcher
          Row(
            children: [
              Expanded(
                child: BrushButton(
                  label: 'MYTHIC',
                  icon: BrushIconType.scroll,
                  isPrimary: isMyth,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  onPressed: () =>
                      setState(() => _selectedBanner = GachaBannerId.mythClass),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BrushButton(
                  label: 'STANDARD',
                  icon: BrushIconType.paths,
                  isPrimary: isStandard,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  onPressed: () => setState(
                    () => _selectedBanner = GachaBannerId.standardClass,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BrushButton(
                  label: 'RELICS',
                  icon: BrushIconType.artifact,
                  isPrimary: isRelic,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  onPressed: () => setState(
                    () => _selectedBanner = GachaBannerId.artifactSummon,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Active Banner Card
          DryBrushFrame(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isMyth
                            ? 'MYTHIC ALTAR · MYTH LEGENDS & HEROES'
                            : (isStandard
                                  ? 'STANDARD SCROLL · 12 STANDARD PATHS ONLY'
                                  : 'RELIC FORGE · ${combat.activePath.displayName.toUpperCase()}'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ),
                    BrushButton(
                      label: 'RATES',
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      onPressed: () => _showRatesDialog(context, colors),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  isMyth
                      ? 'Summon Myths, Legendary Humans, and Anime Legends (Nezha, '
                            'Gilgamesh, Tesla, Mahoraga, Sukuna, Gojo, Frieren & more). '
                            '50/50 with 12 Standard Paths; dupes raise Ink Imprints (I0–I6).'
                      : (isStandard
                            ? 'Half-cost Oracle Ink banner pulling exclusively from the '
                                  '12 Standard Paths to raise Standard Ink Imprints (I0–I6).'
                            : 'Summons ${combat.activePath.displayName} artifacts scaled to '
                                  'Highest Floor (F${combat.highestFloor}).'),
                  style: TextStyle(fontSize: 11, color: colors.inkBody),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _TagChip(
                      text:
                          'PITY ${bannerState.pityCount}/$kGachaHardPity (SOFT $kGachaSoftPityStart+)',
                      colors: colors,
                      highlight: bannerState.pityCount >= kGachaSoftPityStart,
                    ),
                    if (isMyth)
                      _TagChip(
                        text: bannerState.guaranteedFeatured
                            ? 'NEXT: GUARANTEED MYTH'
                            : 'NEXT: 50/50',
                        colors: colors,
                        highlight: bannerState.guaranteedFeatured,
                      ),
                    _TagChip(
                      text: 'TOTAL PULLS: ${bannerState.totalPulls}',
                      colors: colors,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: BrushButton(
                        label: 'PULL 1x ($singleCost)',
                        isPrimary: balance >= singleCost,
                        onPressed: balance >= singleCost
                            ? () => _triggerPull(1)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: BrushButton(
                        label: 'PULL 10x ($tenCost)',
                        isPrimary: balance >= tenCost,
                        onPressed: balance >= tenCost
                            ? () => _triggerPull(10)
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Cost paid in $currencyLabel · '
                  '${isMyth ? "+1/kill, +10/boss" : "Drop & Salvage artifacts"}',
                  style: TextStyle(fontSize: 10, color: colors.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Startup 1,000 Pulls Milestone Event
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '1,000 STARTUP PULLS (200 EVERY 10 FLOORS)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < kStartupPullMilestoneFloors.length; i++)
                      _MilestoneChip(
                        floor: kStartupPullMilestoneFloors[i],
                        claimed: combat.isPullMilestoneClaimed(i),
                        canClaim: combat.canClaimPullMilestone(i),
                        colors: colors,
                        onClaim: () {
                          if (combat.hapticsEnabled) {
                            HapticFeedback.selectionClick();
                          }
                          controller.claimPullMilestone(i);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({
    required this.text,
    required this.colors,
    this.highlight = false,
  });

  final String text;
  final AspilosColors colors;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: highlight ? colors.inkPrimary : colors.surfaceRecessed,
        border: Border.all(color: colors.borderControl),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: highlight ? colors.onInkPrimary : colors.inkPrimary,
        ),
      ),
    );
  }
}

class _MilestoneChip extends StatelessWidget {
  const _MilestoneChip({
    required this.floor,
    required this.claimed,
    required this.canClaim,
    required this.colors,
    required this.onClaim,
  });

  final int floor;
  final bool claimed;
  final bool canClaim;
  final AspilosColors colors;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final label = claimed
        ? 'F$floor · CLAIMED'
        : (canClaim ? 'F$floor · CLAIM 200' : 'F$floor · 200');
    return BrushButton(
      label: label,
      isPrimary: canClaim,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      onPressed: canClaim ? onClaim : null,
    );
  }
}

class _SummonRevealDialog extends StatefulWidget {
  const _SummonRevealDialog({
    required this.result,
    required this.reduceFlash,
    required this.onClose,
  });

  final GachaPullBatchResult result;
  final bool reduceFlash;
  final VoidCallback onClose;

  @override
  State<_SummonRevealDialog> createState() => _SummonRevealDialogState();
}

class _SummonRevealDialogState extends State<_SummonRevealDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.reduceFlash ? 1 : 420),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _accentForEntry(GachaPullEntry entry, AspilosColors colors) {
    if (entry.pathId != null) {
      return colors.pathColorFor(entry.pathId!);
    }
    if (entry.artifact != null) {
      return colors.rarityInkAt(entry.artifact!.rarity.tierIndex);
    }
    return switch (entry.tier) {
      GachaOutcomeTier.mythClass => colors.statusWarning,
      GachaOutcomeTier.standardClass => colors.inkPrimary,
      GachaOutcomeTier.rare => colors.statusSuccess,
      GachaOutcomeTier.common => colors.inkMuted,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final bloomColor = widget.result.highestArtifactRarity != null
        ? colors.rarityInkAt(widget.result.highestArtifactRarity!.tierIndex)
        : (widget.result.highestTier == GachaOutcomeTier.mythClass
              ? colors.statusWarning
              : colors.inkPrimary);

    return Dialog(
      backgroundColor: colors.canvasBg,
      insetPadding: const EdgeInsets.all(14),
      child: Stack(
        children: [
          if (!widget.reduceFlash)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) => CustomPaint(
                    painter: _InkBloomPainter(
                      progress: _controller.value,
                      color: bloomColor,
                    ),
                  ),
                ),
              ),
            ),
          DryBrushFrame(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${widget.result.bannerId.displayName.toUpperCase()} · '
                  '${widget.result.entries.length}x RESULTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final entry in widget.result.entries)
                          SizedBox(
                            width: widget.result.entries.length == 1
                                ? 240
                                : 132,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colors.surfaceRecessed,
                                border: Border.all(
                                  color: _accentForEntry(entry, colors),
                                  width:
                                      entry.tier == GachaOutcomeTier.mythClass
                                      ? 2.0
                                      : 1.0,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: _accentForEntry(entry, colors),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    entry.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: colors.inkBody,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: BrushButton(
                    label: 'CONFIRM',
                    isPrimary: true,
                    onPressed: widget.onClose,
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

class _InkBloomPainter extends CustomPainter {
  const _InkBloomPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.max(size.width, size.height) * 0.6;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0 * (1.0 - progress)
      ..color = color.withValues(alpha: 0.35 * (1.0 - progress));
    canvas.drawCircle(center, maxR * progress, paint);
  }

  @override
  bool shouldRepaint(covariant _InkBloomPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
