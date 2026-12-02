import 'package:material_ui/material_ui.dart';

import '../../domain/offline_projection.dart';
import '../../domain/path_id.dart';
import '../../theme/aspilos_colors.dart';

/// Modal dialog summarizing offline progression (or clock rollback notice)
/// upon returning to ÁSPILOS (`specs.md §5.8`, `docs/PALETTE.md §3 & §8`).
class OfflineSummaryDialog extends StatelessWidget {
  const OfflineSummaryDialog({
    super.key,
    required this.result,
    required this.activePath,
    required this.onDismiss,
  });

  final OfflineProjectionResult result;
  final PathId activePath;
  final VoidCallback onDismiss;

  /// Formats [elapsedSeconds] as `Xh Ym` (when >= 1h) or `Xm Ys`.
  static String formatElapsed(double elapsedSeconds) {
    final totalSeconds = elapsedSeconds.isFinite && elapsedSeconds > 0
        ? elapsedSeconds.floor()
        : 0;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final bossFloor = result.blockedBossFloor ?? (result.newFloor + 1);
    final farmFloor = bossFloor > 1 ? bossFloor - 1 : 1;

    return Dialog(
      backgroundColor: colors.canvasBg,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(2),
        side: BorderSide(color: colors.inkPrimary, width: 2),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Semantics(
                header: true,
                child: Text(
                  result.clockRollbackDetected
                      ? '[!] CLOCK ROLLBACK DETECTED'
                      : 'OFFLINE SUMMARY',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: result.clockRollbackDetected
                        ? colors.statusWarning
                        : colors.inkPrimary,
                  ),
                ),
              ),
              Divider(color: colors.dividerSubtle, height: 24, thickness: 1),
              if (result.clockRollbackDetected) ...<Widget>[
                Text(
                  'Device clock moved backward. Offline progression paused with zero losses.',
                  style: TextStyle(fontSize: 13, color: colors.inkBody),
                ),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          'ELAPSED',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: colors.inkMuted,
                          ),
                        ),
                        Text(
                          formatElapsed(result.elapsedSeconds),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.inkPrimary,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (result.wasCappedAtMax)
                      _StatusBadge(
                        label: '[12H CAP]',
                        color: colors.statusWarning,
                        backgroundColor: colors.canvasBg,
                      ),
                  ],
                ),
              ),
              if (result.hitBossWall) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.canvasBg,
                    border: Border.all(color: colors.statusWarning, width: 1.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '[!] BOSS WALL',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: colors.statusWarning,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Blocked at Floor $bossFloor — Farming F$farmFloor, Retry Boss ready',
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.inkBody,
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceRecessed,
                  border: Border.all(color: colors.borderControl, width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _MetricRow(
                      label: 'FLOOR',
                      value: 'Floor ${result.newFloor}',
                      colors: colors,
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'BOSSES DEFEATED',
                      value: '${result.bossesDefeated}',
                      colors: colors,
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'GAINED MATERIAL',
                      value:
                          '+${result.gainedMaterial.formatCompact()} ${activePath.materialName}',
                      colors: colors,
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'GAINED GOLD',
                      value: '+${result.gainedGold.formatCompact()} Gold',
                      colors: colors,
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: 'GAINED EXP',
                      value: '+${result.gainedExp.formatCompact()} EXP',
                      colors: colors,
                    ),
                    const SizedBox(height: 8),
                    _MetricRow(
                      label: '${activePath.displayName.toUpperCase()} PATH',
                      value: 'Lv. ${result.newPathLevel} / 100',
                      colors: colors,
                    ),
                  ],
                ),
              ),
              if (result.newlyMastered) ...<Widget>[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.canvasBg,
                    border: Border.all(color: colors.statusSuccess, width: 1.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        '[MASTERED]',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          color: colors.statusSuccess,
                        ),
                      ),
                      Text(
                        '${activePath.displayName} Lv. 100 Ultimate unlocked',
                        style: TextStyle(fontSize: 13, color: colors.inkBody),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.inkPrimary,
                      foregroundColor: colors.onInkPrimary,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    onPressed: onDismiss,
                    child: const Text(
                      'CONTINUE',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  final String label;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: color,
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.colors,
  });

  final String label;
  final String value;
  final AspilosColors colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 2,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: colors.inkMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: colors.inkBody,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
