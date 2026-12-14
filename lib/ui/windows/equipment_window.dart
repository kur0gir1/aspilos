import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/artifact.dart';
import '../../domain/journal.dart';
import '../../domain/combat_engine.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Maps each of the 5 [ArtifactSlot] values to its dedicated sumi-e piece icon.
BrushIconType brushIconForArtifactSlot(ArtifactSlot slot) {
  switch (slot) {
    case ArtifactSlot.weapon:
      return BrushIconType.sword;
    case ArtifactSlot.inkstone:
      return BrushIconType.inkstone;
    case ArtifactSlot.seal:
      return BrushIconType.seal;
    case ArtifactSlot.scroll:
      return BrushIconType.scroll;
    case ArtifactSlot.mantle:
      return BrushIconType.mantle;
  }
}

bool _isHighContrastCard(int? tierIdx) =>
    tierIdx == ArtifactRarity.white.tierIndex ||
    tierIdx == ArtifactRarity.black.tierIndex;

String _formatArtifactRoll(ArtifactStatRoll roll, {double? overrideValue}) {
  final v = overrideValue ?? roll.value;
  final valStr = roll.type.isPercent
      ? '+${v.toStringAsFixed(1)}%'
      : '+${v.toStringAsFixed(1)}';
  return '${roll.type.displayName} $valStr';
}

/// Window 2: Class-Scoped 5-Piece Equipment, Automation, Set Bonuses & Bag.
class EquipmentWindow extends ConsumerWidget {
  const EquipmentWindow({super.key});

  Future<void> _showItemDialog(BuildContext context, String itemId) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ArtifactDetailDialog(itemId: itemId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.activePath,
          c.journal.builds,
          c.equippedArtifacts,
          c.artifactBag,
          c.autoSalvageRarity,
          c.autoUpgradeArtifacts,
          c.inkDust,
          c.reforgeStones,
          c.masteredCount,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final summary = combat.statSummary;
    final activeClassName = combat.activePath.displayName;
    final classAccent = colors.pathColorFor(combat.activePath);
    final sortedBag = List<ArtifactItem>.of(combat.activeClassBag)
      ..sort((a, b) => b.powerScore.compareTo(a.powerScore));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Class-Scoped Loadout Header
          Text(
            '${activeClassName.toUpperCase()} ARTIFACTS (5 SLOTS)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: classAccent,
            ),
          ),
          const SizedBox(height: 6),

          // 2. Quick Automation Bar
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              BrushButton(
                label: 'EQUIP BEST',
                icon: BrushIconType.artifact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                onPressed: controller.equipBestArtifacts,
              ),
              BrushButton(
                label:
                    'AUTO UPGRADE: ${combat.autoUpgradeArtifacts ? 'ON' : 'OFF'}',
                icon: BrushIconType.upgrade,
                isPrimary: combat.autoUpgradeArtifacts,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                onPressed: () => controller.setAutoUpgradeArtifacts(
                  !combat.autoUpgradeArtifacts,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              'SAVED BUILDS · ${activeClassName.toUpperCase()}',
              style: TextStyle(fontSize: 12, color: classAccent),
            ),
            children: [
              const Text(
                'Saves equipped gear and Ultimate sockets. Lock saved gear to protect it from salvage.',
                style: TextStyle(fontSize: 11),
              ),
              for (final name in buildNames)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(name),
                    TextButton(
                      onPressed: () async {
                        if (combat.journal.builds.containsKey(
                          '${combat.activePath.id}:$name',
                        )) {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Replace $name build?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Replace'),
                                ),
                              ],
                            ),
                          );
                          if (ok != true || !context.mounted) return;
                        }
                        controller.saveBuild(name);
                      },
                      child: const Text('Save'),
                    ),
                    TextButton(
                      onPressed:
                          combat.journal.builds.containsKey(
                            '${combat.activePath.id}:$name',
                          )
                          ? () {
                              final ok = controller.restoreBuild(name);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok ? '$name equipped' : 'Cannot restore. Check missing gear, sockets and bag space.',
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: const Text('Equip'),
                    ),
                  ],
                ),
            ],
          ),
          // 3. Equipped 5-Piece Loadout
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
                          combat.equippedArtifacts[slot]!.id,
                        )
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 10),

          // 4. Active Class Set Bonuses (2-pc & 4-pc)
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

          // 5. Auto-Salvage Filter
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

          // 6. Class-Scoped Bag Header + Salvage Unlocked
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '${activeClassName.toUpperCase()} BAG (${sortedBag.length})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: classAccent,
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
                'No $activeClassName artifacts in bag yet. Defeat enemies to farm class sets!',
                style: TextStyle(fontSize: 12, color: colors.inkMuted),
              ),
            )
          else
            for (final item in sortedBag) ...[
              _BagArtifactTile(
                item: item,
                onTap: () => _showItemDialog(context, item.id),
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
    final highContrast = _isHighContrastCard(tierIdx);
    final accentColor = tierIdx != null
        ? colors.rarityInkAt(tierIdx)
        : colors.inkMuted;
    final slotLabelColor = highContrast ? accentColor : colors.inkMuted;
    final mainStatColor = highContrast ? accentColor : colors.inkPrimary;
    final mainLabel = item == null
        ? null
        : _formatArtifactRoll(
            item!.mainStat,
            overrideValue: item!.effectiveMainValue,
          );

    return Semantics(
      button: onTap != null,
      label: item == null
          ? '${slot.displayName} slot empty'
          : '${slot.displayName} equipped: ${item!.rarity.tag} '
                '${item!.setPath.displayName} +${item!.enhanceLevel}, '
                '$mainLabel',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 156, minHeight: 48),
        child: SizedBox(
          width: 156,
          child: InkWell(
            onTap: onTap,
            child: DryBrushFrame(
              rarityIndex: tierIdx,
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      BrushIcon(
                        type: brushIconForArtifactSlot(slot),
                        size: 16,
                        color: accentColor,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          slot.displayName.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: slotLabelColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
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
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mainLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: mainStatColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BagArtifactTile extends StatelessWidget {
  const _BagArtifactTile({required this.item, required this.onTap});

  final ArtifactItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final tierIdx = item.rarity.tierIndex;
    final highContrast = _isHighContrastCard(tierIdx);
    final accentColor = colors.rarityInkAt(tierIdx);
    final primaryTextColor = highContrast ? accentColor : colors.inkPrimary;
    final bodyTextColor = highContrast ? accentColor : colors.inkBody;
    final mutedTextColor = highContrast ? accentColor : colors.inkMuted;
    final dividerColor = highContrast
        ? accentColor.withValues(alpha: 0.25)
        : colors.dividerSubtle;
    final mainLabel = _formatArtifactRoll(
      item.mainStat,
      overrideValue: item.effectiveMainValue,
    );

    return Semantics(
      button: true,
      label:
          '${item.rarity.tag} ${kSetCatalog[item.setPath]!.setName} '
          '${item.slot.displayName} +${item.enhanceLevel}, $mainLabel',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: InkWell(
          onTap: onTap,
          child: DryBrushFrame(
            rarityIndex: tierIdx,
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section 1: Header (Slot icon, rarity badge, set/slot/+N, floor, lock)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    BrushIcon(
                      type: brushIconForArtifactSlot(item.slot),
                      size: 18,
                      color: accentColor,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '[${item.rarity.tag}]',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                          ),
                          Text(
                            '${kSetCatalog[item.setPath]!.setName} • '
                            '${item.slot.displayName} +${item.enhanceLevel}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: primaryTextColor,
                            ),
                          ),
                          Text(
                            'F${item.itemFloor}',
                            style: TextStyle(
                              fontSize: 11,
                              color: mutedTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.isLocked) ...[
                      const SizedBox(width: 6),
                      BrushIcon(
                        type: BrushIconType.lock,
                        size: 16,
                        color: accentColor,
                      ),
                    ],
                  ],
                ),

                // Section 2: Main Stat (larger, bolder)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Container(height: 1, color: dividerColor),
                ),
                Text(
                  mainLabel,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: primaryTextColor,
                  ),
                ),

                // Section 3: Substats (& Unique Effect on White+) (smaller font)
                if (item.substats.isNotEmpty ||
                    (item.uniqueEffect != null &&
                        item.rarity.hasUniqueEffect)) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Container(height: 1, color: dividerColor),
                  ),
                  for (final sub in item.substats)
                    Text(
                      '• ${_formatArtifactRoll(sub)}'
                      '${sub.upgradeCount > 0 ? ' (+${sub.upgradeCount})' : ''}',
                      style: TextStyle(fontSize: 11, color: bodyTextColor),
                    ),
                  if (item.uniqueEffect != null &&
                      item.rarity.hasUniqueEffect) ...[
                    const SizedBox(height: 2),
                    Text(
                      'UNIQUE: ${item.uniqueEffect!.displayName}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArtifactDetailDialog extends ConsumerWidget {
  const _ArtifactDetailDialog({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (
          c.equippedArtifacts,
          c.artifactBag,
          c.inkDust,
          c.reforgeStones,
          c.activePathProgress,
          c.cookRampStacks,
          c.characterLevel,
          c.masteredCount,
          c.shrineLevels,
        );
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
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
      for (final bagItem in combat.activeClassBag) {
        if (bagItem.id == itemId) {
          found = bagItem;
          break;
        }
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
    final currentDps = CombatEngine.estimateEffectiveDps(combat);
    final projectedDps = isEquipped
        ? currentDps
        : CombatEngine.estimateEffectiveDps(
            CombatEngine.equipArtifact(combat, item.id),
          );
    final tierIdx = item.rarity.tierIndex;
    final highContrast = _isHighContrastCard(tierIdx);
    final accentColor = colors.rarityInkAt(tierIdx);
    final primaryTextColor = highContrast ? accentColor : colors.inkPrimary;
    final bodyColor = highContrast ? accentColor : colors.inkBody;
    final mutedColor = highContrast ? accentColor : colors.inkMuted;
    final dividerColor = highContrast
        ? accentColor.withValues(alpha: 0.25)
        : colors.dividerSubtle;
    final enhanceCost = ArtifactEnhancer.enhanceCost(item);
    final canEnhance = !item.isMaxEnhanced && combat.inkDust >= enhanceCost;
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Section 1: Header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: BrushIcon(
                              type: brushIconForArtifactSlot(item.slot),
                              size: 22,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '[${item.rarity.tag}] '
                                  '${item.slot.displayName.toUpperCase()} '
                                  '+${item.enhanceLevel}/${item.maxEnhanceLevel}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${kSetCatalog[item.setPath]!.setName} '
                                  '(${item.setPath.displayName}) • '
                                  'Floor ${item.itemFloor}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: bodyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (item.isLocked) ...[
                            const SizedBox(width: 6),
                            BrushIcon(
                              type: BrushIconType.lock,
                              size: 18,
                              color: accentColor,
                            ),
                          ],
                        ],
                      ),

                      // Section 2: Main Stat (larger, bolder)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Container(height: 1, color: dividerColor),
                      ),
                      Text(
                        'MAIN STAT',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _formatArtifactRoll(
                          item.mainStat,
                          overrideValue: item.effectiveMainValue,
                        ),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: primaryTextColor,
                        ),
                      ),

                      // Section 3: Substats & Unique Effect (smaller font)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Container(height: 1, color: dividerColor),
                      ),
                      Text(
                        'SUBSTATS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: mutedColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final sub in item.substats)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '• ${_formatArtifactRoll(sub)}'
                            '${sub.upgradeCount > 0 ? ' (+${sub.upgradeCount})' : ''}',
                            style: TextStyle(fontSize: 12, color: bodyColor),
                          ),
                        ),
                      if (item.uniqueEffect != null &&
                          item.rarity.hasUniqueEffect) ...[
                        const SizedBox(height: 8),
                        Text(
                          'UNIQUE: ${item.uniqueEffect!.displayName}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.uniqueEffect!.describeForRarity(
                            item.rarity,
                            masteredCount: combat.masteredCount,
                          ),
                          style: TextStyle(fontSize: 12, color: bodyColor),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              if (!isEquipped)
                Text(
                  'DPS  ${currentDps.formatCompact()} → ${projectedDps.formatCompact()}',
                  style: TextStyle(
                    color: primaryTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              // Section 4: Dedicated Actions Footer
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 10),
                child: Container(height: 1, color: dividerColor),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: SingleChildScrollView(
                  child: Wrap(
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
                        label: item.isMaxEnhanced
                            ? 'MAX +${item.maxEnhanceLevel}'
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
                          label:
                              'SALVAGE (+${reward.dust.formatCompact()} DUST)',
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
