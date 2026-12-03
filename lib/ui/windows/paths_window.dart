import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/bignum.dart';
import '../../domain/formulas.dart';
import '../../domain/path_catalog.dart';
import '../../domain/path_id.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 4: All 6 Launch Paths, Mastery Ledger, and free Path switching.
class PathsWindow extends ConsumerWidget {
  const PathsWindow({super.key});

  BrushIconType _iconForPath(PathId path) {
    return switch (path) {
      PathId.warrior => BrushIconType.sword,
      PathId.mage => BrushIconType.orbs,
      PathId.rogue => BrushIconType.dagger,
      PathId.scribe => BrushIconType.quill,
      PathId.cook => BrushIconType.cleaver,
      PathId.blacksmith => BrushIconType.anvil,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'PATHS & MASTERY LEDGER (${combat.masteredCount}/6 MASTERED)',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (final pathId in PathId.values) ...[
            _PathCard(
              pathId: pathId,
              iconType: _iconForPath(pathId),
              spec: kPathCatalog[pathId]!,
              progress: combat.paths[pathId]!,
              materialStock: combat.materials[pathId.materialId] ?? BigNum.zero,
              isActive: combat.activePath == pathId,
              onSelect: () {
                if (combat.hapticsEnabled) {
                  HapticFeedback.selectionClick();
                }
                controller.switchPath(pathId);
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.pathId,
    required this.iconType,
    required this.spec,
    required this.progress,
    required this.materialStock,
    required this.isActive,
    required this.onSelect,
  });

  final PathId pathId;
  final BrushIconType iconType;
  final PathSpec spec;
  final dynamic progress;
  final BigNum materialStock;
  final bool isActive;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final pathColor = colors.pathColorFor(pathId);
    final statusText = isActive
        ? 'ACTIVE'
        : (progress.isMastered
              ? 'MASTERED'
              : (progress.level > 1 || progress.statLevel > 0
                    ? 'IN PROGRESS'
                    : 'UNTOUCHED'));

    return MergeSemantics(
      child: InkWell(
        onTap: onSelect,
        child: DryBrushFrame(
          isSelected: isActive,
          borderColor: isActive ? pathColor : null,
          backgroundColor: isActive ? colors.surfaceRecessed : colors.canvasBg,
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrushIcon(type: iconType, size: 22, color: pathColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          pathId.displayName.toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: pathColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          color: isActive
                              ? colors.inkPrimary
                              : colors.surfaceRecessed,
                          child: Text(
                            '[$statusText]',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isActive
                                  ? colors.onInkPrimary
                                  : (progress.isMastered
                                        ? colors.statusSuccess
                                        : colors.inkBody),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lv. ${progress.level}/$kMaxPathLevel • '
                      '${spec.statName} +${progress.statLevel}',
                      style: TextStyle(fontSize: 11, color: colors.inkBody),
                    ),
                    Text(
                      '${pathId.materialName}: ${materialStock.formatCompact()} • '
                      'Ult: ${spec.ultimateName}',
                      style: TextStyle(fontSize: 11, color: colors.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
