import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/artifact.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 2: 5-Piece Class Equipment, 2pc/4pc Set Bonuses, Auto-Salvage & 100-Slot Bag.
class EquipmentWindow extends ConsumerWidget {
  const EquipmentWindow({super.key});

  String _formatRoll(ArtifactStatRoll roll, {double? overrideValue}) {
    final v = overrideValue ?? roll.value;
    final valStr = roll.type.isPercent
        ? '+${v.toStringAsFixed(1)}%'
        : '+${v.toStringAsFixed(1)}';
    return '${roll.type.displayName} $valStr';
  }

  Future<void> _showItemDialog(
    BuildContext context,
    WidgetRef ref,
    String itemId,
  ) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _ArtifactDetailDialog(itemId: itemId, formatRoll: _formatRoll),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final summary = combat.statSummary;
    final sortedBag = List<ArtifactItem>.of(combat.artifactBag)
      ..sort((a, b) => b.powerScore.compareTo(a.powerScore));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Equipped 5-Piece Loadout
          Text(
            'EQUIPPED ARTIFACTS (5 SLOTS + FLEX OFF-PIECE)',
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
              for (final slot in ArtifactSlot.values)
                _EquippedSlotTile(
                  slot: slot,
                  item: combat.equippedArtifacts[slot],
                  onTap: combat.equippedArtifacts[slot] != null
                      ? () => _showItemDialog(
                          context,
                          ref,
                          combat.equippedArtifacts[slot]!.id,
                        )
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Active Class Set Bonuses (2-pc & 4-pc)
          if (summary.activeSetBonuses.isNotEmpty) ...[
            Text(
              'ACTIVE SET BONUSES',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
              ),
            ),
            const SizedBox(height: 6),
            for (final bonus in summary.activeSetBonuses) ...[
              DryBrushFrame(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${kSetCatalog[bonus.pathId]!.setName.toUpperCase()} '
                      '(${bonus.pieceCount}/5)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.statusSuccess,
                      ),
                    ),
                    Text(
                      '2pc: ${kSetCatalog[bonus.pathId]!.twoPieceDesc}',
                      style: TextStyle(fontSize: 11, color: colors.inkBody),
                    ),
                    if (bonus.hasFourPiece)
                      Text(
                        '4pc: ${kSetCatalog[bonus.pathId]!.fourPieceDesc}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.inkPrimary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
            ],
          ],

          // 3. Auto-Salvage Filter & Bulk Salvage
          Text(
            'AUTO-SALVAGE BELOW RARITY',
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
              BrushButton(
                label: 'OFF',
                isPrimary: combat.autoSalvageRarity < 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                onPressed: () => controller.setAutoSalvageRarity(-1),
              ),
              for (final rarity in ArtifactRarity.values)
                if (rarity != ArtifactRarity.red)
                  BrushButton(
                    label: '< ${rarity.displayName.toUpperCase()}',
                    isPrimary: combat.autoSalvageRarity == rarity.tierIndex,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    onPressed: () =>
                        controller.setAutoSalvageRarity(rarity.tierIndex),
                  ),
            ],
          ),
          const SizedBox(height: 10),

          // 4. Bag Header + Salvage All Unlocked
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'BAG (${sortedBag.length}/$kMaxArtifactBagCapacity)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.inkMuted,
                ),
              ),
              BrushButton(
                label: 'SALVAGE UNLOCKED',
                icon: BrushIconType.salvage,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                onPressed: sortedBag.any((a) => !a.isLocked)
                    ? controller.salvageAllUnlocked
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (sortedBag.isEmpty)
            DryBrushFrame(
              padding: const EdgeInsets.all(12),
              child: Text(
                'No bagged artifacts yet. Defeat enemies to farm class sets!',
                style: TextStyle(fontSize: 12, color: colors.inkMuted),
              ),
            )
          else
            for (final item in sortedBag) ...[
              _BagArtifactTile(
                item: item,
                mainLabel: _formatRoll(
                  item.mainStat,
                  overrideValue: item.effectiveMainValue,
                ),
                onTap: () => _showItemDialog(context, ref, item.id),
              ),
              const SizedBox(height: 6),
            ],
        ],
      ),
    );
  }
}

class _EquippedSlotTile extends StatelessWidget {
  const _EquippedSlotTile({
    required this.slot,
    required this.item,
    required this.onTap,
  });

  final ArtifactSlot slot;
  final ArtifactItem? item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final tierIdx = item?.rarity.tierIndex;
    final textColor = tierIdx != null
        ? (tierIdx == ArtifactRarity.black.tierIndex
              ? colors.rarityInkAt(tierIdx)
              : colors.rarityInkAt(tierIdx))
        : colors.inkMuted;

    return Semantics(
      button: onTap != null,
      label: item == null
          ? '${slot.displayName} slot empty'
          : '${slot.displayName} equipped: ${item!.rarity.tag} '
                '${item!.setPath.displayName} +${item!.enhanceLevel}',
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 150,
          child: DryBrushFrame(
            rarityIndex: tierIdx,
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.displayName.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: tierIdx == ArtifactRarity.black.tierIndex
                        ? textColor
                        : colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                if (item == null)
                  Text(
                    'EMPTY',
                    style: TextStyle(fontSize: 12, color: colors.inkMuted),
                  )
                else ...[
                  Text(
                    '[${item!.rarity.tag}] +${item!.enhanceLevel}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                  Text(
                    kSetCatalog[item!.setPath]!.setName,
                    style: TextStyle(
                      fontSize: 11,
                      color: tierIdx == ArtifactRarity.black.tierIndex
                          ? textColor
                          : colors.inkBody,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BagArtifactTile extends StatelessWidget {
  const _BagArtifactTile({
    required this.item,
    required this.mainLabel,
    required this.onTap,
  });

  final ArtifactItem item;
  final String mainLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final tierIdx = item.rarity.tierIndex;
    final primaryTextColor = colors.rarityInkAt(tierIdx);
    final isBlackCard = tierIdx == ArtifactRarity.black.tierIndex;

    return Semantics(
      button: true,
      label:
          '${item.rarity.tag} ${kSetCatalog[item.setPath]!.setName} '
          '${item.slot.displayName}, $mainLabel',
      child: InkWell(
        onTap: onTap,
        child: DryBrushFrame(
          rarityIndex: tierIdx,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      children: [
                        Text(
                          '[${item.rarity.tag}]',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: primaryTextColor,
                          ),
                        ),
                        Text(
                          '${kSetCatalog[item.setPath]!.setName} • '
                          '${item.slot.displayName} (+${item.enhanceLevel})',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isBlackCard
                                ? primaryTextColor
                                : colors.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$mainLabel • F${item.itemFloor}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isBlackCard ? primaryTextColor : colors.inkBody,
                      ),
                    ),
                  ],
                ),
              ),
              if (item.isLocked)
                BrushIcon(
                  type: BrushIconType.lock,
                  size: 16,
                  color: primaryTextColor,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArtifactDetailDialog extends ConsumerWidget {
  const _ArtifactDetailDialog({required this.itemId, required this.formatRoll});

  final String itemId;
  final String Function(ArtifactStatRoll roll, {double? overrideValue})
  formatRoll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    ArtifactItem? found;
    var isEquipped = false;
    for (final eq in combat.equippedArtifacts.values) {
      if (eq != null && eq.id == itemId) {
        found = eq;
        isEquipped = true;
        break;
      }
    }
    if (found == null) {
      for (final bagItem in combat.artifactBag) {
        if (bagItem.id == itemId) {
          found = bagItem;
          break;
        }
      }
    }

    if (found == null) {
      return Dialog(
        backgroundColor: colors.canvasBg,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BrushButton(
            label: 'CLOSE',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }

    final item = found;
    final tierIdx = item.rarity.tierIndex;
    final titleColor = colors.rarityInkAt(tierIdx);
    final isBlack = tierIdx == ArtifactRarity.black.tierIndex;
    final bodyColor = isBlack ? titleColor : colors.inkBody;
    final enhanceCost = ArtifactEnhancer.enhanceCost(item);
    final canEnhance =
        item.enhanceLevel < kMaxArtifactEnhanceLevel &&
        combat.inkDust >= enhanceCost;
    final canReforge =
        item.rarity.hasUniqueEffect &&
        !item.isLocked &&
        combat.reforgeStones > 0;
    final reward = ArtifactEnhancer.salvageReward(
      item,
      yieldMultiplier: combat.statSummary.salvageYieldMultiplier,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DryBrushFrame(
          rarityIndex: tierIdx,
          padding: const EdgeInsets.all(14),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '[${item.rarity.tag}] ${item.slot.displayName.toUpperCase()} '
                  '+${item.enhanceLevel}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${kSetCatalog[item.setPath]!.setName} (${item.setPath.displayName}) '
                  '• Floor ${item.itemFloor}',
                  style: TextStyle(fontSize: 12, color: bodyColor),
                ),
                const SizedBox(height: 8),
                Text(
                  'MAIN: ${formatRoll(item.mainStat, overrideValue: item.effectiveMainValue)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                for (final sub in item.substats)
                  Text(
                    '• ${formatRoll(sub)}',
                    style: TextStyle(fontSize: 12, color: bodyColor),
                  ),
                if (item.uniqueEffect != null &&
                    item.rarity.hasUniqueEffect) ...[
                  const SizedBox(height: 8),
                  Text(
                    'UNIQUE: ${item.uniqueEffect!.displayName}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  Text(
                    item.uniqueEffect!.describeForRarity(
                      item.rarity,
                      masteredCount: combat.masteredCount,
                    ),
                    style: TextStyle(fontSize: 12, color: bodyColor),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (!isEquipped)
                      BrushButton(
                        label: 'EQUIP',
                        icon: BrushIconType.artifact,
                        isPrimary: true,
                        onPressed: () {
                          controller.equipArtifact(item.id);
                          Navigator.of(context).pop();
                        },
                      )
                    else
                      BrushButton(
                        label: 'UNEQUIP',
                        onPressed: () {
                          controller.unequipArtifact(item.slot);
                          Navigator.of(context).pop();
                        },
                      ),
                    BrushButton(
                      label: item.enhanceLevel >= kMaxArtifactEnhanceLevel
                          ? 'MAX +20'
                          : 'ENHANCE (${enhanceCost.formatCompact()} DUST)',
                      icon: BrushIconType.dust,
                      onPressed: canEnhance
                          ? () => controller.enhanceArtifact(item.id)
                          : null,
                    ),
                    if (item.rarity.hasUniqueEffect)
                      BrushButton(
                        label: 'REFORGE (1 STONE)',
                        icon: BrushIconType.reforge,
                        onPressed: canReforge
                            ? () => controller.reforgeArtifact(item.id)
                            : null,
                      ),
                    BrushButton(
                      label: item.isLocked ? 'UNLOCK' : 'LOCK',
                      icon: BrushIconType.lock,
                      onPressed: () => controller.toggleArtifactLock(item.id),
                    ),
                    if (!isEquipped)
                      BrushButton(
                        label: 'SALVAGE (+${reward.dust.formatCompact()} DUST)',
                        icon: BrushIconType.salvage,
                        onPressed: item.isLocked
                            ? null
                            : () {
                                controller.salvageArtifact(item.id);
                                Navigator.of(context).pop();
                              },
                      ),
                    BrushButton(
                      label: 'CLOSE',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
