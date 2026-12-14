import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/artifact.dart';
import '../../domain/journal.dart';
import '../widgets/living_scroll.dart';
import '../../domain/combat_engine.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 6: Full Player Stat Window breaking down Base, Path Level-Ups,
/// Gold Upgrades, Equipment, Set Bonuses, Shrines, and Resonance.
class StatsWindow extends ConsumerWidget {
  const StatsWindow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.characterLevel,
          c.journal.elites,
          c.journal.bosses,
          c.scribeProfile.hankoRadical,
          c.scribeProfile.unlockedTitleCount,
          c.scribeProfile.username,
          c.activePath,
          c.activePathProgress,
          c.currentFloor,
          c.highestFloor,
          c.masteredCount,
          c.baseStatLevels,
          c.shrineLevels,
          c.equippedArtifacts,
          c.sockets,
          c.cookRampStacks,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final s = combat.statSummary;
    final liveDps = CombatEngine.estimateEffectiveDps(combat);
    final offlineHours = (s.offlineCapSeconds / 3600).toStringAsFixed(0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BrushIcon(
                      type: BrushIconType.stats,
                      size: 18,
                      color: colors.inkPrimary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'COMBAT TOTALS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _StatRow('Effective DPS', liveDps.formatCompact(), colors),
                _StatRow(
                  'Flat Strike Base',
                  s.totalFlatStrike.formatCompact(),
                  colors,
                ),
                _StatRow(
                  'Strike % Bonus',
                  '+${(s.strikePercentBonus * 100).toStringAsFixed(1)}%',
                  colors,
                ),
                _StatRow(
                  'Attack Speed',
                  '${s.attackSpeed.toStringAsFixed(2)} / sec',
                  colors,
                ),
                _StatRow(
                  'Crit Chance',
                  '${(s.critChance * 100).toStringAsFixed(1)}%',
                  colors,
                ),
                _StatRow(
                  'Crit Multiplier',
                  '${s.critMultiplier.toStringAsFixed(2)}x',
                  colors,
                ),
                _StatRow(
                  'Boss Damage',
                  '${s.bossDamageMult.toStringAsFixed(2)}x',
                  colors,
                ),
                _StatRow(
                  'Boss Armor Shred',
                  combat.armorShred <= 0
                      ? '0.0%'
                      : '-${(combat.armorShred * 100).toStringAsFixed(1)}%',
                  colors,
                ),
                _StatRow(
                  'Global Resonance (${combat.masteredCount}/16 Mastered)',
                  '${s.globalResonance.formatCompact()}x',
                  colors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${combat.scribeProfile.hasCustomUsername ? combat.scribeProfile.username.toUpperCase() : "GLOBAL CHARACTER LEVEL"} '
                  '(LV. ${combat.characterLevel} • ${s.totalPathLevelUps} LVL UPS)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _StatRow(
                  'Base Strike Bonus',
                  '+${s.pathLevelUpStrikeBonus.formatCompact()}',
                  colors,
                ),
                _StatRow(
                  'Strike % Bonus',
                  '+${(s.pathLevelUpStrikePercentBonus * 100).toStringAsFixed(0)}%',
                  colors,
                ),
                _StatRow(
                  'Level Power Multiplier',
                  '${s.characterPowerMultiplier.formatCompact()}x',
                  colors,
                ),
                _StatRow(
                  'Attack Speed Bonus',
                  '+${s.pathLevelUpApsBonus.toStringAsFixed(3)} / sec',
                  colors,
                ),
                _StatRow(
                  'Crit Chance Bonus',
                  '+${(s.pathLevelUpCritChanceBonus * 100).toStringAsFixed(2)}%',
                  colors,
                ),
                _StatRow(
                  'Crit Mult Bonus',
                  '+${s.pathLevelUpCritMultBonus.toStringAsFixed(2)}x',
                  colors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ECONOMY & SHRINE TOTALS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                _StatRow(
                  'Gold Multiplier',
                  '${s.goldMultiplier.toStringAsFixed(2)}x',
                  colors,
                ),
                _StatRow(
                  'Material Multiplier',
                  '${s.materialMultiplier.toStringAsFixed(2)}x',
                  colors,
                ),
                _StatRow(
                  'Class Level Mat Bonus (Lv.${combat.activePathProgress.level})',
                  '${s.classLevelMaterialMult.toStringAsFixed(2)}x',
                  colors,
                ),
                _StatRow(
                  'Artifact Drop Chance',
                  '${(s.artifactDropChance * 100).toStringAsFixed(1)}%',
                  colors,
                ),
                _StatRow(
                  'Boss Timer Limit',
                  '${s.bossTimerSeconds.toStringAsFixed(1)}s',
                  colors,
                ),
                _StatRow('Offline Cap', '${offlineHours}h', colors),
                _StatRow(
                  'Salvage Yield',
                  '${s.salvageYieldMultiplier.toStringAsFixed(2)}x',
                  colors,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INK CODEX · LANDSCAPES',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colors.inkPrimary,
                  ),
                ),
                _StatRow('Elite victories', '${combat.journal.elites}', colors),
                _StatRow('Boss victories', '${combat.journal.bosses}', colors),
                _StatRow(
                  '10 elites · +5% gold',
                  combat.journal.eliteReward
                      ? 'Earned'
                      : '${combat.journal.elites}/10',
                  colors,
                ),
                _StatRow(
                  '10 bosses · +5% materials',
                  combat.journal.bossReward
                      ? 'Earned'
                      : '${combat.journal.bosses}/10',
                  colors,
                ),
                _StatRow(
                  'Titles',
                  '${combat.scribeProfile.unlockedTitleCount} / ${combat.scribeProfile.titles.length}',
                  colors,
                ),
                const SizedBox(height: 8),
                for (final entry in landscapes.indexed)
                  _StatRow(
                    'F${entry.$1 * 100 + 1}',
                    combat.highestFloor > entry.$1 * 100
                        ? entry.$2
                        : 'Undiscovered',
                    colors,
                  ),
              ],
            ),
          ),
          LivingScroll(combat: combat),
          if (s.activeSetBonuses.isNotEmpty) ...[
            const SizedBox(height: 8),
            DryBrushFrame(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EQUIPPED SET BONUSES',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final bonus in s.activeSetBonuses)
                    Text(
                      '• ${kSetCatalog[bonus.pathId]!.setName} '
                      '(${bonus.pieceCount}/5): '
                      '${kSetCatalog[bonus.pathId]!.twoPieceDesc}'
                      '${bonus.hasFourPiece ? " | ${kSetCatalog[bonus.pathId]!.fourPieceDesc}" : ""}',
                      style: TextStyle(fontSize: 11, color: colors.inkBody),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value, this.colors);

  final String label;
  final String value;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 11, color: colors.inkBody),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
