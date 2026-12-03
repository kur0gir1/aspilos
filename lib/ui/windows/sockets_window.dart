import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/formulas.dart';
import '../../domain/path_catalog.dart';
import '../../domain/path_id.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/brush_icons.dart';
import '../widgets/sheets.dart';

/// Window 3: 5 Discipline Sockets (unlocked at Floors 100, 200, 300, 400, 500).
class SocketsWindow extends ConsumerWidget {
  const SocketsWindow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    ref.watch(
      gameControllerProvider.select((s) {
        final c = s.combat;
        return (c.highestFloor, c.paths, c.sockets, c.hapticsEnabled);
      }),
    );
    final combat = ref.read(gameControllerProvider).combat;
    final resonance = globalResonance(combat.masteredCount);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                BrushIcon(
                  type: BrushIconType.socket,
                  size: 18,
                  color: colors.inkPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'DISCIPLINE SOCKETS • RESONANCE ${resonance.formatCompact()}x '
                    '(${combat.masteredCount}/6 MASTERED)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: colors.inkPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < kSocketUnlockFloors.length; i++) ...[
            _SocketRowCard(
              socketIndex: i,
              unlockFloor: kSocketUnlockFloors[i],
              unlocked: isSocketUnlocked(i, combat.highestFloor),
              equipped: combat.sockets[i],
              onTap: () => showSocketPickerSheet(context, i),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _SocketRowCard extends StatelessWidget {
  const _SocketRowCard({
    required this.socketIndex,
    required this.unlockFloor,
    required this.unlocked,
    required this.equipped,
    required this.onTap,
  });

  final int socketIndex;
  final int unlockFloor;
  final bool unlocked;
  final PathId? equipped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final spec = equipped != null ? kPathCatalog[equipped!] : null;

    return Semantics(
      button: true,
      label: !unlocked
          ? 'Socket ${socketIndex + 1}, locked until Floor $unlockFloor'
          : (equipped == null
                ? 'Socket ${socketIndex + 1}, empty, tap to equip Ultimate'
                : 'Socket ${socketIndex + 1}, equipped with ${spec!.ultimateName}'),
      child: InkWell(
        onTap: onTap,
        child: DryBrushFrame(
          backgroundColor: equipped != null
              ? colors.inkPrimary
              : (unlocked ? colors.canvasBg : colors.surfaceRecessed),
          borderColor: equipped != null
              ? colors.inkPrimary
              : colors.borderControl,
          isSelected: equipped != null,
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              BrushIcon(
                type: unlocked ? BrushIconType.socket : BrushIconType.lock,
                size: 18,
                color: equipped != null
                    ? colors.onInkPrimary
                    : colors.inkPrimary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      !unlocked
                          ? 'SOCKET ${socketIndex + 1} [LOCKED — F$unlockFloor]'
                          : (spec == null
                                ? 'SOCKET ${socketIndex + 1} [EMPTY — TAP TO EQUIP]'
                                : 'SOCKET ${socketIndex + 1}: '
                                      '${spec.ultimateName.toUpperCase()}'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: equipped != null
                            ? colors.onInkPrimary
                            : colors.inkPrimary,
                      ),
                    ),
                    if (spec != null)
                      Text(
                        '${equipped!.displayName}: ${spec.ultimateDescription}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colors.onInkPrimary,
                        ),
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
