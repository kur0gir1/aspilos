import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/save_portability_service.dart';
import '../../domain/grand_trial.dart';
import '../../domain/scribe_profile.dart';
import '../../state/game_controller.dart';
import '../../theme/aspilos_colors.dart';
import '../widgets/brush_frame.dart';
import '../widgets/hanko_stamp.dart';

/// Offline-first Scribe Profile, Inscription Hanko designer, Milestone Titles,
/// and Save Portability (JSON v6 + SHA-256) window.
class ScribeProfileWindow extends ConsumerStatefulWidget {
  const ScribeProfileWindow({super.key});

  @override
  ConsumerState<ScribeProfileWindow> createState() =>
      _ScribeProfileWindowState();
}

class _ScribeProfileWindowState extends ConsumerState<ScribeProfileWindow> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _customRadicalController =
      TextEditingController();
  String? _portabilityStatus;
  bool _portabilityIsError = false;
  bool _busyPortability = false;
  bool _syncedInitial = false;

  @override
  void dispose() {
    _nameController.dispose();
    _customRadicalController.dispose();
    super.dispose();
  }

  Future<void> _exportSave() async {
    setState(() {
      _busyPortability = true;
      _portabilityStatus = null;
    });
    try {
      final controller = ref.read(gameControllerProvider.notifier);
      await controller.flushToDatabase();
      final db = ref.read(appDatabaseProvider);
      final json = await SavePortabilityService.exportSave(db);
      await Clipboard.setData(ClipboardData(text: json));
      if (!mounted) return;
      setState(() {
        _portabilityIsError = false;
        _portabilityStatus =
            'Exported JSON v${SavePortabilityService.currentSchemaVersion} '
            '(${(json.length / 1024).toStringAsFixed(1)} KB) & copied to clipboard.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _portabilityIsError = true;
        _portabilityStatus = 'Export failed: $e';
      });
    } finally {
      if (mounted) setState(() => _busyPortability = false);
    }
  }

  Future<void> _importFromClipboardDirect() async {
    setState(() {
      _busyPortability = true;
      _portabilityStatus = null;
    });
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      final text = data?.text ?? '';
      if (text.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _portabilityIsError = true;
          _portabilityStatus =
              'Clipboard is empty. Copy an exported ÁSPILOS JSON save first.';
        });
        return;
      }
      if (!mounted) return;
      await _confirmAndImport(text);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _portabilityIsError = true;
        _portabilityStatus = 'Could not read clipboard: $e';
      });
    } finally {
      if (mounted) setState(() => _busyPortability = false);
    }
  }

  Future<void> _promptManualPasteImport() async {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    var draft = '';
    final pasted = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.canvasBg,
          title: Text(
            'PASTE SAVE JSON',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: colors.inkPrimary,
            ),
          ),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: TextField(
                maxLines: 7,
                onChanged: (v) => draft = v,
                style: TextStyle(fontSize: 12, color: colors.inkBody),
                decoration: InputDecoration(
                  hintText: 'Paste exported ÁSPILOS JSON save here...',
                  hintStyle: TextStyle(color: colors.inkMuted),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: colors.borderControl),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                foregroundColor: colors.inkBody,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 44),
                backgroundColor: colors.inkPrimary,
                foregroundColor: colors.onInkPrimary,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(draft),
              child: const Text('VALIDATE & CONTINUE'),
            ),
          ],
        );
      },
    );

    if (pasted == null || pasted.trim().isEmpty || !mounted) return;
    await _confirmAndImport(pasted);
  }

  Future<void> _recover() async {
    final saves = await SavePortabilityService.recoverySaves(
      ref.read(appDatabaseProvider),
    );
    if (!mounted) return;
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Before recent imports'),
        children: [
          if (saves.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No backups yet. The last three pre-import saves will appear here.',
              ),
            ),
          for (var i = 0; i < saves.length; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, saves[i]),
              child: Text(
                i == 0
                    ? 'Most recent backup'
                    : 'Backup from ${i + 1} imports ago',
              ),
            ),
        ],
      ),
    );
    if (selected != null && mounted) await _confirmAndImport(selected);
  }

  Future<void> _confirmAndImport(String rawJson) async {
    final colors = Theme.of(context).extension<AspilosColors>()!;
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
            'Importing replaces your local progression only if JSON structure '
            'and SHA-256 checksum pass validation.',
            style: TextStyle(fontSize: 13, color: colors.inkBody),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                foregroundColor: colors.inkBody,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('CANCEL'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(48, 44),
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

    setState(() {
      _busyPortability = true;
      _portabilityStatus = null;
    });
    try {
      await ref
          .read(gameControllerProvider.notifier)
          .importWithRecovery(rawJson);
      if (!mounted) return;
      final refreshed = ref.read(gameControllerProvider).combat.scribeProfile;
      _nameController.text = refreshed.username;
      setState(() {
        _portabilityIsError = false;
        _portabilityStatus = 'Save imported and verified cleanly!';
      });
    } on SaveImportException catch (e) {
      if (!mounted) return;
      setState(() {
        _portabilityIsError = true;
        _portabilityStatus = 'Import rejected (${e.code}): ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _portabilityIsError = true;
        _portabilityStatus = 'Unexpected import error: $e';
      });
    } finally {
      if (mounted) setState(() => _busyPortability = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AspilosColors>()!;
    final combat = ref.watch(gameControllerProvider).combat;
    final controller = ref.read(gameControllerProvider.notifier);
    final profile = combat.scribeProfile;
    final doctrine = profile.doctrine;

    if (!_syncedInitial) {
      _syncedInitial = true;
      _nameController.text = profile.username;
    }

    final totalTrialTiers = combat.grandTrials.values.fold<int>(
      0,
      (sum, r) => sum + r.highestTierCleared,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. SCRIBE IDENTITY & SEAL HEADER CARD
          DryBrushFrame(
            backgroundColor: colors.surfaceRecessed,
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HankoStamp(radical: profile.hankoRadical, size: 54),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.username,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: colors.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        color: colors.inkPrimary,
                        child: Text(
                          profile.activeTitle.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: colors.onInkPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Peak DPS: ${profile.peakDps.formatCompact()}/s  •  '
                        'Max Floor: F${combat.highestFloor}  •  '
                        'Trials: $totalTrialTiers/${GrandTrialId.values.length * kGrandTrialBrackets.length}',
                        style: TextStyle(fontSize: 11, color: colors.inkBody),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 2. EDITABLE SCRIBE MONIKER
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SCRIBE MONIKER (1–24 CHARS)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        maxLength: 24,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.inkPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          counterText: '',
                          hintText: 'Enter Scribe name...',
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: colors.borderControl),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(64, 42),
                        backgroundColor: colors.inkPrimary,
                        foregroundColor: colors.onInkPrimary,
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: () {
                        if (combat.hapticsEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        controller.updateScribeProfile(
                          username: _nameController.text,
                        );
                      },
                      child: const Text('INSCRIBE'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 3. INSCRIPTION HANKO (CUSTOM PLAYER SEAL)
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INSCRIPTION HANKO SEAL · PASSIVE DOCTRINE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${doctrine.name}: ${doctrine.summary}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: colors.statusDanger,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final preset in kPresetHankoDoctrines)
                      InkWell(
                        onTap: () {
                          if (combat.hapticsEnabled) {
                            HapticFeedback.selectionClick();
                          }
                          controller.updateScribeProfile(
                            hankoRadical: preset.radical,
                          );
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: profile.hankoRadical == preset.radical
                                ? colors.statusDanger.withValues(alpha: 0.14)
                                : colors.canvasBg,
                            border: Border.all(
                              color: profile.hankoRadical == preset.radical
                                  ? colors.statusDanger
                                  : colors.borderControl,
                              width: profile.hankoRadical == preset.radical
                                  ? 2.0
                                  : 1.2,
                            ),
                          ),
                          child: Text(
                            preset.radical,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: colors.statusDanger,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customRadicalController,
                        maxLength: 2,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.inkPrimary,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          counterText: '',
                          hintText: 'Or carve any 1 custom kanji/character...',
                          hintStyle: TextStyle(
                            fontSize: 11,
                            color: colors.inkMuted,
                          ),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: colors.borderControl),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(64, 42),
                        foregroundColor: colors.statusDanger,
                        side: BorderSide(
                          color: colors.statusDanger,
                          width: 1.5,
                        ),
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: () {
                        final raw = _customRadicalController.text.trim();
                        if (raw.isEmpty) return;
                        if (combat.hapticsEnabled) {
                          HapticFeedback.selectionClick();
                        }
                        controller.updateScribeProfile(hankoRadical: raw);
                      },
                      child: const Text('CARVE'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 4. MILESTONE TITLES LEDGER
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MILESTONE TITLES (${profile.unlockedTitleCount}/${kScribeTitleCatalog.length})',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 8),
                for (final spec in kScribeTitleCatalog) ...[
                  Builder(
                    builder: (context) {
                      final st = profile.titles[spec.titleKey];
                      final unlocked = st?.isUnlocked ?? spec.unlockedByDefault;
                      final equipped = profile.activeTitle == spec.displayTitle;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: equipped
                              ? colors.surfaceRecessed
                              : colors.canvasBg,
                          border: Border.all(
                            color: equipped
                                ? colors.inkPrimary
                                : colors.borderControl,
                            width: equipped ? 1.8 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    spec.displayTitle,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: unlocked
                                          ? colors.inkPrimary
                                          : colors.inkMuted,
                                    ),
                                  ),
                                  Text(
                                    spec.unlockRequirement,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: colors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (equipped)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                color: colors.inkPrimary,
                                child: Text(
                                  'EQUIPPED',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: colors.onInkPrimary,
                                  ),
                                ),
                              )
                            else if (unlocked)
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(64, 34),
                                  foregroundColor: colors.inkPrimary,
                                  side: BorderSide(color: colors.inkPrimary),
                                  shape: const RoundedRectangleBorder(),
                                ),
                                onPressed: () {
                                  if (combat.hapticsEnabled) {
                                    HapticFeedback.selectionClick();
                                  }
                                  controller.updateScribeProfile(
                                    activeTitle: spec.displayTitle,
                                  );
                                },
                                child: const Text('EQUIP'),
                              )
                            else
                              Icon(
                                Icons.lock_outline,
                                size: 16,
                                color: colors.inkMuted,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 5. SAVE PORTABILITY (JSON v6 + SHA-256 — FIXED PASTE & FEEDBACK)
          DryBrushFrame(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LOCAL SAVE BACKUP (JSON v${SavePortabilityService.currentSchemaVersion} + SHA-256)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: colors.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Auto-cleans clipboard whitespace, quotes, and code fences.',
                  style: TextStyle(fontSize: 10.5, color: colors.inkMuted),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 42),
                        backgroundColor: colors.inkPrimary,
                        foregroundColor: colors.onInkPrimary,
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: _busyPortability ? null : _exportSave,
                      child: const Text('EXPORT & COPY JSON'),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 42),
                        foregroundColor: colors.inkPrimary,
                        side: BorderSide(color: colors.inkPrimary, width: 1.5),
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: _busyPortability
                          ? null
                          : _importFromClipboardDirect,
                      child: const Text('PASTE FROM CLIPBOARD'),
                    ),
                    OutlinedButton(
                      onPressed: _busyPortability ? null : _recover,
                      child: const Text('RESTORE BACKUP'),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 42),
                        foregroundColor: colors.inkBody,
                        side: BorderSide(
                          color: colors.borderControl,
                          width: 1.2,
                        ),
                        shape: const RoundedRectangleBorder(),
                      ),
                      onPressed: _busyPortability
                          ? null
                          : _promptManualPasteImport,
                      child: const Text('MANUAL PASTE'),
                    ),
                  ],
                ),
                if (_portabilityStatus != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          (_portabilityIsError
                                  ? colors.statusDanger
                                  : colors.statusSuccess)
                              .withValues(alpha: 0.12),
                      border: Border.all(
                        color: _portabilityIsError
                            ? colors.statusDanger
                            : colors.statusSuccess,
                      ),
                    ),
                    child: Text(
                      _portabilityStatus!,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _portabilityIsError
                            ? colors.statusDanger
                            : colors.statusSuccess,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
