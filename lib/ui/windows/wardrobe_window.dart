import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/combat_state.dart';
import '../../domain/path_catalog.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';

/// Window 5: Independent Signature Brush Layer Wardrobe & Z-Order controls.
class WardrobeWindow extends ConsumerWidget {
  const WardrobeWindow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (c.paths, c.strokes);
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final ordered = List<StrokeLayerState>.of(combat.strokes)
      ..sort((a, b) => a.drawOrder.compareTo(b.drawOrder));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'SIGNATURE BRUSH WARDROBE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.inkMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (var index = 0; index < ordered.length; index++) ...[
            _WardrobeRow(
              stroke: ordered[index],
              index: index,
              totalCount: ordered.length,
              mastered:
                  combat.paths[ordered[index].sourcePath]?.isMastered ?? false,
              onToggle: () =>
                  controller.toggleStrokeVisibility(ordered[index].strokeId),
              onMoveBack: index > 0
                  ? () => controller.moveStrokeOrder(
                      ordered[index].strokeId,
                      index - 1,
                    )
                  : null,
              onMoveForward: index < ordered.length - 1
                  ? () => controller.moveStrokeOrder(
                      ordered[index].strokeId,
                      index + 1,
                    )
                  : null,
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _WardrobeRow extends StatelessWidget {
  const _WardrobeRow({
    required this.stroke,
    required this.index,
    required this.totalCount,
    required this.mastered,
    required this.onToggle,
    required this.onMoveBack,
    required this.onMoveForward,
  });

  final StrokeLayerState stroke;
  final int index;
  final int totalCount;
  final bool mastered;
  final VoidCallback onToggle;
  final VoidCallback? onMoveBack;
  final VoidCallback? onMoveForward;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final spec = kPathCatalog[stroke.sourcePath]!;

    return DryBrushFrame(
      padding: EdgeInsets.zero,
      child: Material(
        color: colors.canvasBg,
        child: Column(
          children: [
            SwitchListTile(
              value: mastered && stroke.isVisible,
              onChanged: mastered ? (_) => onToggle() : null,
              activeThumbColor: colors.onInkPrimary,
              activeTrackColor: colors.inkPrimary,
              inactiveThumbColor: colors.inkBody,
              inactiveTrackColor: colors.surfaceRecessed,
              title: Row(
                children: [
                  BrushIcon(
                    type: mastered
                        ? BrushIconType.wardrobe
                        : BrushIconType.lock,
                    size: 16,
                    color: colors.inkPrimary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${stroke.sourcePath.displayName.toUpperCase()} '
                      '${mastered ? "" : "[LOCKED LV. 100]"}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.inkPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                spec.brushDescription,
                style: TextStyle(fontSize: 11, color: colors.inkMuted),
              ),
            ),
            if (mastered)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Row(
                  children: [
                    Text(
                      'LAYER ORDER: ${index + 1}/$totalCount',
                      style: TextStyle(fontSize: 11, color: colors.inkMuted),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Move layer back',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.arrow_upward,
                        color: onMoveBack != null
                            ? colors.inkPrimary
                            : colors.inkMuted,
                      ),
                      onPressed: onMoveBack,
                    ),
                    IconButton(
                      tooltip: 'Move layer forward',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(
                        Icons.arrow_downward,
                        color: onMoveForward != null
                            ? colors.inkPrimary
                            : colors.inkMuted,
                      ),
                      onPressed: onMoveForward,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
