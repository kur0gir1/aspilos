import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

/// Outcome of a Track 1 Shorebird OTA patch check/download.
enum OtaUpdateStatus { unavailable, upToDate, patchReady, error }

/// Result returned by [OtaUpdateService.checkAndDownloadPatch].
class OtaUpdateResult {
  const OtaUpdateResult({
    required this.status,
    required this.message,
    this.currentPatchNumber,
  });

  final OtaUpdateStatus status;
  final String message;
  final int? currentPatchNumber;
}

/// Thin wrapper around [ShorebirdUpdater] that degrades cleanly in debug
/// builds, tests, or environments without `shorebird.yaml`.
class OtaUpdateService {
  OtaUpdateService({ShorebirdUpdater? updater})
    : _updater = updater ?? ShorebirdUpdater();

  final ShorebirdUpdater _updater;

  /// Whether Shorebird OTA is active for this running binary.
  bool get isAvailable {
    try {
      return _updater.isAvailable;
    } catch (_) {
      return false;
    }
  }

  /// Reads the active Shorebird patch number, or `null` if running the base
  /// release or when Shorebird is unavailable.
  Future<int?> readCurrentPatchNumber() async {
    if (!isAvailable) return null;
    try {
      final patch = await _updater.readCurrentPatch();
      return patch?.number;
    } catch (_) {
      return null;
    }
  }

  /// Checks for a signed Dart OTA patch and downloads it if available.
  /// Never throws; returns an [OtaUpdateResult] for UI presentation.
  Future<OtaUpdateResult> checkAndDownloadPatch({
    UpdateTrack track = UpdateTrack.stable,
  }) async {
    if (!isAvailable) {
      return const OtaUpdateResult(
        status: OtaUpdateStatus.unavailable,
        message: 'OTA patches are unavailable in this build.',
      );
    }

    final currentPatch = await readCurrentPatchNumber();

    try {
      final status = await _updater.checkForUpdate(track: track);
      switch (status) {
        case UpdateStatus.unavailable:
          return OtaUpdateResult(
            status: OtaUpdateStatus.unavailable,
            currentPatchNumber: currentPatch,
            message: 'OTA patches are unavailable in this build.',
          );
        case UpdateStatus.upToDate:
          final patchSuffix = currentPatch != null
              ? ' (patch #$currentPatch)'
              : '';
          return OtaUpdateResult(
            status: OtaUpdateStatus.upToDate,
            currentPatchNumber: currentPatch,
            message: 'OTA up to date$patchSuffix.',
          );
        case UpdateStatus.restartRequired:
          return OtaUpdateResult(
            status: OtaUpdateStatus.patchReady,
            currentPatchNumber: currentPatch,
            message: 'Patch ready — restart to apply.',
          );
        case UpdateStatus.outdated:
          await _updater.update(track: track);
          return OtaUpdateResult(
            status: OtaUpdateStatus.patchReady,
            currentPatchNumber: currentPatch,
            message: 'Patch ready — restart to apply.',
          );
      }
    } on UpdateException catch (e) {
      return OtaUpdateResult(
        status: OtaUpdateStatus.error,
        currentPatchNumber: currentPatch,
        message: 'OTA update failed: ${e.message}',
      );
    } catch (_) {
      return OtaUpdateResult(
        status: OtaUpdateStatus.error,
        currentPatchNumber: currentPatch,
        message: 'Unexpected error while checking for OTA patches.',
      );
    }
  }
}

final otaUpdateServiceProvider = Provider<OtaUpdateService>((ref) {
  return OtaUpdateService();
});
