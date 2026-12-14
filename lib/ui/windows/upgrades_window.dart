import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/combat_engine.dart';
import '../../domain/combat_state.dart';
import '../../domain/currencies.dart';
import '../../domain/formulas.dart';
import '../../domain/path_catalog.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 1: Active Path Specialty (Unique Material) + Gold Base Stats + Boss Seal Shrines.
class UpgradesWindow extends ConsumerWidget {
  const UpgradesWindow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.activePath,
          c.activePathProgress,
          c.activeMaterialAmount,
          c.costMultiplier,
          c.gold,
          c.equippedArtifacts,
          c.sockets,
          c.bossSeals,
          c.baseStatLevels,
          c.shrineLevels,
          c.specialtyBuyMode,
          c.hapticsEnabled,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    final recommended = CombatEngine.bestDamageUpgrade(combat);
    final activePath = combat.activePath;
    final pathColor = colors.pathColorFor(activePath);
    final buyMode = combat.specialtyBuyMode;
    final spec = kPathCatalog[activePath]!;
    final progress = combat.activePathProgress;
    final expFraction = (progress.isMastered || progress.level >= kMaxPathLevel)
        ? 1.0
        : progress.exp.ratioTo(pathExpRequired(progress.level)).clamp(0.0, 1.0);

    final bulk = CombatEngine.computeStatBulkBuy(
      currentStatLevel: progress.statLevel,
      availableMaterial: combat.activeMaterialAmount,
      costMultiplier: combat.costMultiplier,
      mode: buyMode,
    );
    final nextSingleCost = CombatEngine.nextStatCost(combat);
    final canAffordSpecialty = bulk.levels > 0;
    final displayCost = canAffordSpecialty ? bulk.totalCost : nextSingleCost;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Active Class Specialty (Unique Material)
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    BrushIcon(
                      type: BrushIconType.material,
                      size: 18,
                      color: pathColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${activePath.displayName.toUpperCase()} SPECIALTY '
                        '[Lv. ${progress.level}/$kMaxPathLevel]',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: pathColor,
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
                      '${activePath.displayName} EXP ${(expFraction * 100).round()} percent',
                  child: LinearProgressIndicator(
                    value: expFraction,
                    minHeight: 7,
                    backgroundColor: colors.surfaceRecessed,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.inkPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final mode in StatBuyMode.values)
                      BrushButton(
                        label: switch (mode) {
                          StatBuyMode.x1 => '1x',
                          StatBuyMode.x10 => '10x',
                          StatBuyMode.max => 'MAX',
                        },
                        isPrimary: buyMode == mode,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        onPressed: () => controller.setSpecialtyBuyMode(mode),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                BrushButton(
                  label: canAffordSpecialty
                      ? 'UPGRADE ${spec.statName.toUpperCase()} (+${bulk.levels})\n'
                            '${displayCost.formatCompact()} ${activePath.materialName}'
                      : 'NEED ${displayCost.formatCompact()} ${activePath.materialName.toUpperCase()}\n'
                            '${spec.statName} Lv.${progress.statLevel}',
                  semanticLabel: canAffordSpecialty
                      ? 'Upgrade ${spec.statName} plus ${bulk.levels} for ${displayCost.formatCompact()} ${activePath.materialName}'
                      : 'Need ${displayCost.formatCompact()} ${activePath.materialName} for ${spec.statName}',
                  icon: BrushIconType.upgrade,
                  isPrimary: canAffordSpecialty,
                  accentColor: canAffordSpecialty ? pathColor : null,
                  enableHaptics: combat.hapticsEnabled,
                  enableHoldRepeat: true,
                  onPressed: canAffordSpecialty
                      ? () => controller.upgradeActiveStat(buyMode)
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 2. Universal Base Stats (Gold)
          Text(
            'UNIVERSAL BASE STATS (GOLD)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          if (recommended != null)
            Text(
              'Best DPS per gold now · ${recommended.displayName}',
              style: TextStyle(color: colors.inkBody, fontSize: 12),
            ),
          for (final stat in BaseStatType.values) ...[
            _BaseStatCard(
              stat: stat,
              level: combat.baseStatLevels[stat] ?? 0,
              gold: combat.gold,
              hapticsEnabled: combat.hapticsEnabled,
              onUpgrade: () => controller.upgradeBaseStat(stat),
            ),
            const SizedBox(height: 6),
          ],
          const SizedBox(height: 6),

          // 3. Account Shrines (Boss Seals)
          Text(
            'ACCOUNT SHRINES (BOSS SEALS)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (final shrine in ShrineType.values) ...[
            _ShrineCard(
              shrine: shrine,
              level: combat.shrineLevels[shrine] ?? 0,
              seals: combat.bossSeals,
              hapticsEnabled: combat.hapticsEnabled,
              onUpgrade: () => controller.upgradeShrine(shrine),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _BaseStatCard extends StatelessWidget {
  const _BaseStatCard({
    required this.stat,
    required this.level,
    required this.gold,
    required this.hapticsEnabled,
    required this.onUpgrade,
  });

  final BaseStatType stat;
  final int level;
  final dynamic gold;
  final bool hapticsEnabled;
  final VoidCallback onUpgrade;

  String _formatBonus(BaseStatType type, int level) {
    final bonus = type.bonusAtLevel(level);
    return switch (type) {
      BaseStatType.strike => '+${type.bigBonusAtLevel(level).formatCompact()}',
      BaseStatType.attackSpeed => '+${bonus.toStringAsFixed(2)}/s',
      BaseStatType.critChance => '+${(bonus * 100).toStringAsFixed(1)}%',
      BaseStatType.critMultiplier => '+${bonus.toStringAsFixed(2)}x',
      BaseStatType.goldGain => '+${(bonus * 100).toStringAsFixed(0)}%',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final cost = stat.costForLevel(level);
    final isMaxed = stat.maxLevel != null && level >= stat.maxLevel!;
    final canAfford = !isMaxed && gold >= cost;

    return DryBrushFrame(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${stat.displayName.toUpperCase()} Lv.$level'
                  '${stat.maxLevel != null ? "/${stat.maxLevel}" : ""}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                Text(
                  'Bonus: ${_formatBonus(stat, level)}',
                  style: TextStyle(fontSize: 11, color: colors.inkBody),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BrushButton(
            label: isMaxed ? 'MAX' : '${cost.formatCompact()}G',
            icon: BrushIconType.gold,
            isPrimary: canAfford,
            enableHaptics: hapticsEnabled,
            enableHoldRepeat: true,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            onPressed: canAfford ? onUpgrade : null,
          ),
        ],
      ),
    );
  }
}

class _ShrineCard extends StatelessWidget {
  const _ShrineCard({
    required this.shrine,
    required this.level,
    required this.seals,
    required this.hapticsEnabled,
    required this.onUpgrade,
  });

  final ShrineType shrine;
  final int level;
  final int seals;
  final bool hapticsEnabled;
  final VoidCallback onUpgrade;

  String _formatBonus(ShrineType type, double bonus) {
    return switch (type) {
      ShrineType.artifactDrop => '+${(bonus * 100).toStringAsFixed(1)}%',
      ShrineType.bossTimer => '+${bonus.toStringAsFixed(0)}s',
      ShrineType.offlineCap => '+${(bonus / 3600).toStringAsFixed(0)}h',
      ShrineType.goldMultiplier => '+${(bonus * 100).toStringAsFixed(0)}%',
      ShrineType.salvageYield => '+${(bonus * 100).toStringAsFixed(0)}%',
      ShrineType.strikeAmplifier => '+${(bonus * 100).toStringAsFixed(0)}%',
      ShrineType.bossSlayer => '+${(bonus * 100).toStringAsFixed(0)}%',
      ShrineType.critPower => '+${bonus.toStringAsFixed(2)}x',
      ShrineType.materialHarvest => '+${(bonus * 100).toStringAsFixed(0)}%',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final cost = shrine.sealCostForLevel(level);
    final isMaxed = level >= shrine.maxLevel;
    final canAfford = !isMaxed && seals >= cost;

    return DryBrushFrame(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${shrine.displayName.toUpperCase()} Lv.$level/${shrine.maxLevel}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.inkPrimary,
                  ),
                ),
                Text(
                  'Bonus: ${_formatBonus(shrine, shrine.bonusAtLevel(level))}',
                  style: TextStyle(fontSize: 11, color: colors.inkBody),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BrushButton(
            label: isMaxed ? 'MAX' : '$cost SEALS',
            icon: BrushIconType.seal,
            isPrimary: canAfford,
            enableHaptics: hapticsEnabled,
            enableHoldRepeat: true,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            onPressed: canAfford ? onUpgrade : null,
          ),
        ],
      ),
    );
  }
}
