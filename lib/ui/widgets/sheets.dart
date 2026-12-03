import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/ota_update_service.dart';
import '../../data/save_portability_service.dart';
import '../../data/update_service.dart';
import '../../domain/bignum.dart';
import '../../domain/combat_state.dart';
import '../../domain/formulas.dart';
import '../../domain/path_catalog.dart';
import '../../domain/path_id.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';

final updateServiceProvider = Provider<UpdateService>((ref) {
  final service = UpdateService();
  ref.onDispose(service.dispose);
  return service;
});

Future<void> showPathsLedgerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _PathsLedgerSheet(),
  );
}

Future<void> showSocketPickerSheet(BuildContext context, int socketIndex) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _SocketPickerSheet(socketIndex: socketIndex),
  );
}

Future<void> showWardrobeSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _WardrobeSheet(),
  );
}

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const _SettingsSheet(),
  );
}

class _SheetScaffold extends StatelessWidget {
  const _SheetScaffold({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Material(
          color: colors.canvasBg,
          shape: Border(top: BorderSide(color: colors.inkPrimary, width: 2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                            color: colors.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      icon: Icon(Icons.close, color: colors.inkPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, thickness: 1, color: colors.dividerSubtle),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _PathsLedgerSheet extends ConsumerWidget {
  const _PathsLedgerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    return _SheetScaffold(
      title: 'PATH MASTERY LEDGER (${combat.masteredCount}/6)',
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        itemCount: PathId.values.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final pathId = PathId.values[index];
          final spec = kPathCatalog[pathId]!;
          final progress = combat.paths[pathId]!;
          final stock = combat.materials[pathId.materialId] ?? BigNum.zero;
          final isActive = combat.activePath == pathId;

          final statusText = isActive
              ? 'ACTIVE'
              : (progress.isMastered
                    ? 'MASTERED'
                    : (progress.level > 1 || progress.statLevel > 0
                          ? 'IN PROGRESS'
                          : 'UNTOUCHED'));

          return MergeSemantics(
            child: InkWell(
              onTap: () {
                if (combat.hapticsEnabled) {
                  HapticFeedback.selectionClick();
                }
                controller.switchPath(pathId);
                Navigator.of(context).pop();
              },
              child: Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isActive ? colors.surfaceRecessed : colors.canvasBg,
                  border: Border.all(
                    color: isActive ? colors.inkPrimary : colors.borderControl,
                    width: isActive ? 2 : 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          pathId.displayName.toUpperCase(),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.inkPrimary,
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
                              fontSize: 11,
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
                    const SizedBox(height: 6),
                    Text(
                      'Lv. ${progress.level} / $kMaxPathLevel  •  '
                      '${spec.statName} +${progress.statLevel}',
                      style: TextStyle(fontSize: 12, color: colors.inkBody),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${pathId.materialName}: ${stock.formatCompact()}  •  '
                      'Ult: ${spec.ultimateName}',
                      style: TextStyle(fontSize: 12, color: colors.inkMuted),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SocketPickerSheet extends ConsumerWidget {
  const _SocketPickerSheet({required this.socketIndex});

  final int socketIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final requiredMastered = socketIndex + 1;
    final unlocked = isSocketUnlocked(socketIndex, combat.masteredCount);
    final currentEquipped = combat.sockets[socketIndex];

    return _SheetScaffold(
      title: 'DISCIPLINE SOCKET ${socketIndex + 1}',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!unlocked)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceRecessed,
                  border: Border.all(color: colors.borderControl, width: 1.5),
                ),
                child: Text(
                  '[LOCKED] Max out $requiredMastered '
                  '${requiredMastered == 1 ? "class" : "classes"} (Lv. 100) '
                  'to unlock this Discipline Socket '
                  '(${combat.masteredCount} maxed).',
                  style: TextStyle(fontSize: 13, color: colors.inkBody),
                ),
              )
            else ...[
              if (currentEquipped != null) ...[
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.inkPrimary,
                    side: BorderSide(color: colors.inkPrimary, width: 1.5),
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: () {
                    controller.equipSocket(socketIndex, null);
                    Navigator.of(context).pop();
                  },
                  child: const Text('UNEQUIP CURRENT ULTIMATE'),
                ),
                const SizedBox(height: 12),
              ],
              for (final pathId in PathId.values) ...[
                _SocketCandidateTile(
                  pathId: pathId,
                  combat: combat,
                  socketIndex: socketIndex,
                  onEquip: () {
                    if (combat.hapticsEnabled) {
                      HapticFeedback.selectionClick();
                    }
                    controller.equipSocket(socketIndex, pathId);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SocketCandidateTile extends StatelessWidget {
  const _SocketCandidateTile({
    required this.pathId,
    required this.combat,
    required this.socketIndex,
    required this.onEquip,
  });

  final PathId pathId;
  final CombatState combat;
  final int socketIndex;
  final VoidCallback onEquip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final spec = kPathCatalog[pathId]!;
    final progress = combat.paths[pathId]!;
    final equippedHere = combat.sockets[socketIndex] == pathId;
    final equippedElsewhere = !equippedHere && combat.sockets.contains(pathId);
    final canEquip = progress.isMastered && !equippedHere && !equippedElsewhere;

    final badge = equippedHere
        ? '[EQUIPPED]'
        : (equippedElsewhere
              ? '[IN OTHER SOCKET]'
              : (progress.isMastered
                    ? '[READY]'
                    : '[LV. ${progress.level}/100]'));

    return Semantics(
      button: canEquip,
      enabled: canEquip,
      label:
          '${spec.ultimateName} from ${pathId.displayName}, $badge. ${spec.ultimateDescription}',
      child: InkWell(
        onTap: canEquip ? onEquip : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: equippedHere ? colors.surfaceRecessed : colors.canvasBg,
            border: Border.all(
              color: equippedHere ? colors.inkPrimary : colors.borderControl,
              width: equippedHere ? 2 : 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Text(
                    '${pathId.displayName.toUpperCase()}: ${spec.ultimateName}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.inkPrimary,
                    ),
                  ),
                  Text(
                    badge,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: progress.isMastered
                          ? colors.statusSuccess
                          : colors.inkMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                spec.ultimateDescription,
                style: TextStyle(fontSize: 12, color: colors.inkBody),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WardrobeSheet extends ConsumerWidget {
  const _WardrobeSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);

    final ordered = List<StrokeLayerState>.of(combat.strokes)
      ..sort((a, b) => a.drawOrder.compareTo(b.drawOrder));

    return _SheetScaffold(
      title: 'SIGNATURE BRUSH WARDROBE',
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        itemCount: ordered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final stroke = ordered[index];
          final spec = kPathCatalog[stroke.sourcePath]!;
          final mastered = combat.paths[stroke.sourcePath]?.isMastered ?? false;

          return Material(
            color: colors.canvasBg,
            shape: Border.all(color: colors.borderControl, width: 1.5),
            child: Column(
              children: [
                SwitchListTile(
                  value: mastered && stroke.isVisible,
                  onChanged: mastered
                      ? (_) =>
                            controller.toggleStrokeVisibility(stroke.strokeId)
                      : null,
                  activeThumbColor: colors.onInkPrimary,
                  activeTrackColor: colors.inkPrimary,
                  inactiveThumbColor: colors.inkBody,
                  inactiveTrackColor: colors.surfaceRecessed,
                  title: Text(
                    '${stroke.sourcePath.displayName.toUpperCase()} '
                    '${mastered ? "" : "[LOCKED LV. 100]"}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: colors.inkPrimary,
                    ),
                  ),
                  subtitle: Text(
                    spec.brushDescription,
                    style: TextStyle(fontSize: 12, color: colors.inkMuted),
                  ),
                ),
                if (mastered)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: Row(
                      children: [
                        Text(
                          'LAYER ORDER: ${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            color: colors.inkMuted,
                          ),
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
                            color: index > 0
                                ? colors.inkPrimary
                                : colors.inkMuted,
                          ),
                          onPressed: index > 0
                              ? () => controller.moveStrokeOrder(
                                  stroke.strokeId,
                                  index - 1,
                                )
                              : null,
                        ),
                        IconButton(
                          tooltip: 'Move layer forward',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          icon: Icon(
                            Icons.arrow_downward,
                            color: index < ordered.length - 1
                                ? colors.inkPrimary
                                : colors.inkMuted,
                          ),
                          onPressed: index < ordered.length - 1
                              ? () => controller.moveStrokeOrder(
                                  stroke.strokeId,
                                  index + 1,
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SettingsSheet extends ConsumerStatefulWidget {
  const _SettingsSheet();

  @override
  ConsumerState<_SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<_SettingsSheet> {
  String? _statusMessage;
  bool _statusIsError = false;
  bool _checkingUpdates = false;
  UpdateCheckResult? _updateResult;
  OtaUpdateResult? _otaResult;
  bool _downloadingApk = false;
  double? _downloadProgress;
  int _lastProgressPercent = -1;
  ApkUpdateResult? _apkInstallResult;

  Future<void> _exportSave() async {
    final db = ref.read(appDatabaseProvider);
    final controller = ref.read(gameControllerProvider.notifier);
    await controller.flushToDatabase();
    final json = await SavePortabilityService.exportSave(db);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    setState(() {
      _statusIsError = false;
      _statusMessage = 'Save JSON copied to clipboard (SHA-256 verified).';
    });
  }

  Future<void> _promptImportSave() async {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final textController = TextEditingController();

    final pasted = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.canvasBg,
          title: Text(
            'IMPORT SAVE JSON',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.inkPrimary,
            ),
          ),
          content: SizedBox(
            width: 360,
            child: TextField(
              controller: textController,
              maxLines: 6,
              style: TextStyle(fontSize: 12, color: colors.inkBody),
              decoration: InputDecoration(
                hintText: 'Paste exported ÁSPILOS JSON save...',
                hintStyle: TextStyle(color: colors.inkMuted),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: colors.borderControl),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: colors.inkBody,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: colors.inkPrimary,
                foregroundColor: colors.onInkPrimary,
              ),
              onPressed: () =>
                  Navigator.of(dialogContext).pop(textController.text.trim()),
              child: const Text('CONTINUE'),
            ),
          ],
        );
      },
    );
    textController.dispose();

    if (pasted == null || pasted.isEmpty || !mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.canvasBg,
          title: Text(
            '[!] OVERWRITE LOCAL SAVE?',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.statusDanger,
            ),
          ),
          content: Text(
            'Importing this save will permanently replace your current local '
            'progression if checksum and schema validation pass.',
            style: TextStyle(fontSize: 13, color: colors.inkBody),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: colors.inkBody,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: colors.statusDanger,
                foregroundColor: const Color(0xFFFFFFFF),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('OVERWRITE SAVE'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      final db = ref.read(appDatabaseProvider);
      await SavePortabilityService.importSave(db, pasted);
      await ref.read(gameControllerProvider.notifier).reloadFromDatabase();
      if (!mounted) return;
      setState(() {
        _statusIsError = false;
        _statusMessage = 'Save imported and verified cleanly.';
      });
    } on SaveImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _statusIsError = true;
        _statusMessage = 'Import rejected (${e.code}): ${e.message}';
      });
    }
  }

  Future<void> _checkUpdates() async {
    setState(() {
      _checkingUpdates = true;
      _statusMessage = null;
      _apkInstallResult = null;
      _downloadProgress = null;
    });
    final otaFuture = ref
        .read(otaUpdateServiceProvider)
        .checkAndDownloadPatch();
    final apkFuture = ref
        .read(updateServiceProvider)
        .checkForUpdates(force: true);
    final otaResult = await otaFuture;
    final apkResult = await apkFuture;
    if (!mounted) return;
    setState(() {
      _checkingUpdates = false;
      _otaResult = otaResult;
      _updateResult = apkResult;
    });
  }

  Future<void> _downloadAndInstallApk(ReleaseInfo release) async {
    setState(() {
      _downloadingApk = true;
      _downloadProgress = 0.0;
      _lastProgressPercent = 0;
      _apkInstallResult = null;
    });
    final result = await ref
        .read(updateServiceProvider)
        .downloadAndInstallApk(
          release,
          onProgress: (received, total) {
            if (!mounted) return;
            if (total != null && total > 0) {
              final ratio = (received / total).clamp(0.0, 1.0);
              final pct = (ratio * 100).round();
              if (pct != _lastProgressPercent) {
                _lastProgressPercent = pct;
                setState(() => _downloadProgress = ratio);
              }
            } else if (_downloadProgress != null) {
              setState(() => _downloadProgress = null);
            }
          },
        );
    if (!mounted) return;
    setState(() {
      _downloadingApk = false;
      _apkInstallResult = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final uiState = ref.watch(gameControllerProvider);
    final combat = uiState.combat;
    final controller = ref.read(gameControllerProvider.notifier);

    return _SheetScaffold(
      title: 'SETTINGS & SAVE PORTABILITY',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'INK POLARITY (THEME)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in const ['light', 'dark', 'system'])
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      backgroundColor: combat.themeMode == mode
                          ? colors.inkPrimary
                          : colors.canvasBg,
                      foregroundColor: combat.themeMode == mode
                          ? colors.onInkPrimary
                          : colors.inkPrimary,
                      side: BorderSide(color: colors.inkPrimary, width: 1.5),
                      shape: const RoundedRectangleBorder(),
                    ),
                    onPressed: () => controller.setThemeMode(mode),
                    child: Text(mode.toUpperCase()),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: combat.reduceFlash,
              onChanged: controller.setReduceFlash,
              activeThumbColor: colors.onInkPrimary,
              activeTrackColor: colors.inkPrimary,
              inactiveThumbColor: colors.inkBody,
              inactiveTrackColor: colors.surfaceRecessed,
              title: Text(
                'Reduce Critical Hit Flash',
                style: TextStyle(fontSize: 13, color: colors.inkPrimary),
              ),
              subtitle: Text(
                'Disables canvas polarity flash (also follows OS Reduce Motion).',
                style: TextStyle(fontSize: 11, color: colors.inkMuted),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: combat.hapticsEnabled,
              onChanged: controller.setHapticsEnabled,
              activeThumbColor: colors.onInkPrimary,
              activeTrackColor: colors.inkPrimary,
              inactiveThumbColor: colors.inkBody,
              inactiveTrackColor: colors.surfaceRecessed,
              title: Text(
                'Haptic Feedback',
                style: TextStyle(fontSize: 13, color: colors.inkPrimary),
              ),
            ),
            Divider(height: 24, color: colors.dividerSubtle),
            Text(
              'SAVE PORTABILITY (JSON v1 + SHA-256)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: colors.inkPrimary,
                    foregroundColor: colors.onInkPrimary,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: _exportSave,
                  child: const Text('EXPORT SAVE JSON'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: colors.inkPrimary,
                    side: BorderSide(color: colors.inkPrimary, width: 1.5),
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: _promptImportSave,
                  child: const Text('IMPORT SAVE JSON'),
                ),
              ],
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _statusMessage!,
                style: TextStyle(
                  fontSize: 12,
                  color: _statusIsError
                      ? colors.statusDanger
                      : colors.statusSuccess,
                ),
              ),
            ],
            Divider(height: 24, color: colors.dividerSubtle),
            Text(
              'UPDATES (SHOREBIRD OTA + GITHUB RELEASES)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.inkMuted,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                foregroundColor: colors.inkPrimary,
                side: BorderSide(color: colors.inkPrimary, width: 1.5),
                shape: const RoundedRectangleBorder(),
              ),
              onPressed: (_checkingUpdates || _downloadingApk)
                  ? null
                  : _checkUpdates,
              child: Text(
                _checkingUpdates ? 'CHECKING...' : 'CHECK FOR UPDATES',
              ),
            ),
            if (_otaResult != null) ...[
              const SizedBox(height: 8),
              _OtaResultBanner(result: _otaResult!),
            ],
            if (_updateResult != null) ...[
              const SizedBox(height: 8),
              _UpdateResultBanner(result: _updateResult!),
              if (_updateResult!.updateAvailable &&
                  _updateResult!.latestRelease?.apkDownloadUrl != null) ...[
                const SizedBox(height: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    backgroundColor: colors.inkPrimary,
                    foregroundColor: colors.onInkPrimary,
                    shape: const RoundedRectangleBorder(),
                  ),
                  onPressed: _downloadingApk
                      ? null
                      : () => _downloadAndInstallApk(
                          _updateResult!.latestRelease!,
                        ),
                  child: Text(
                    _downloadingApk
                        ? 'DOWNLOADING APK...'
                        : 'DOWNLOAD & INSTALL',
                  ),
                ),
              ],
              if (_downloadingApk) ...[
                const SizedBox(height: 8),
                Semantics(
                  label: _downloadProgress != null
                      ? 'Downloading APK update, ${(_downloadProgress! * 100).round()} percent'
                      : 'Downloading APK update',
                  child: LinearProgressIndicator(
                    value: _downloadProgress,
                    minHeight: 8,
                    backgroundColor: colors.surfaceRecessed,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      colors.inkPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _downloadProgress != null
                      ? 'Downloading & verifying APK... ${(_downloadProgress! * 100).round()}%'
                      : 'Downloading & verifying APK...',
                  style: TextStyle(fontSize: 12, color: colors.inkBody),
                ),
              ],
              if (_apkInstallResult != null) ...[
                const SizedBox(height: 8),
                Text(
                  _apkInstallResult!.message,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        _apkInstallResult!.status ==
                            ApkInstallStatus.launchedInstaller
                        ? colors.statusSuccess
                        : colors.statusWarning,
                  ),
                ),
              ],
            ],
            if (kAspilosDev) ...[
              Divider(height: 24, color: colors.dividerSubtle),
              Text(
                'DEV / QA DIAGNOSTICS (ASPILOS_DEV=true)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.statusWarning,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Last tick: ${uiState.lastTickDurationMs} ms  •  '
                'Anomalies: ${uiState.anomalyLog.length}',
                style: TextStyle(fontSize: 12, color: colors.inkBody),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () =>
                        controller.devInjectFloor(combat.currentFloor + 50),
                    child: const Text('+50 FLOORS'),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => controller.devGrantMaterials(
                      combat.activePath,
                      BigNum.normalize(1.0, 6),
                    ),
                    child: const Text('+1e6 MAT'),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () =>
                        controller.devSimulateOffline(const Duration(hours: 2)),
                    child: const Text('SIM +2H OFFLINE'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UpdateResultBanner extends StatelessWidget {
  const _UpdateResultBanner({required this.result});

  final UpdateCheckResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    if (result.errorMessage != null) {
      return Text(
        '[!] Update check failed (v${result.currentVersion}): '
        '${result.errorMessage}',
        style: TextStyle(fontSize: 12, color: colors.statusWarning),
      );
    }
    if (result.updateAvailable && result.latestRelease != null) {
      final rel = result.latestRelease!;
      return Text(
        '[UPDATE AVAILABLE] ${rel.tag} (current v${result.currentVersion})\n'
        '${rel.releasePageUrl}',
        style: TextStyle(fontSize: 12, color: colors.statusSuccess),
      );
    }
    return Text(
      '[UP TO DATE] Running latest version v${result.currentVersion}.',
      style: TextStyle(fontSize: 12, color: colors.statusSuccess),
    );
  }
}

class _OtaResultBanner extends StatelessWidget {
  const _OtaResultBanner({required this.result});

  final OtaUpdateResult result;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    switch (result.status) {
      case OtaUpdateStatus.patchReady:
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.surfaceRecessed,
            border: Border.all(color: colors.statusSuccess, width: 1.5),
          ),
          child: Text(
            '[PATCH READY] RESTART TO APPLY PATCH\n${result.message}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.statusSuccess,
            ),
          ),
        );
      case OtaUpdateStatus.upToDate:
        return Text(
          '[OTA UP TO DATE] ${result.message}',
          style: TextStyle(fontSize: 12, color: colors.statusSuccess),
        );
      case OtaUpdateStatus.unavailable:
        return Text(
          '[OTA] ${result.message}',
          style: TextStyle(fontSize: 12, color: colors.inkMuted),
        );
      case OtaUpdateStatus.error:
        return Text(
          '[!] ${result.message}',
          style: TextStyle(fontSize: 12, color: colors.statusWarning),
        );
    }
  }
}
