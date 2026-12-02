/// Enforces WCAG 2.3.1 photosensitivity throttling ($\le 2\text{ Hz}$) for
/// critical-hit polarity inversion frames.
class CritFlashController {
  /// Minimum interval between consecutive flash pulses (500 ms = max 2 Hz,
  /// safely below WCAG 2.3.1's 3-flashes-per-second threshold).
  static const int minCooldownMs = 500;

  int? _lastFlashEpochMs;

  /// Returns `true` if a critical-hit flash pulse is permitted at [nowEpochMs].
  ///
  /// Always returns `false` when [reduceFlash] or [disableAnimations] is enabled,
  /// or when fewer than [minCooldownMs] milliseconds have elapsed since the
  /// previous permitted flash.
  bool tryTrigger({
    required int nowEpochMs,
    required bool reduceFlash,
    required bool disableAnimations,
  }) {
    if (reduceFlash || disableAnimations) {
      return false;
    }

    final last = _lastFlashEpochMs;
    if (last != null && nowEpochMs - last < minCooldownMs) {
      return false;
    }

    _lastFlashEpochMs = nowEpochMs;
    return true;
  }

  /// Clears cooldown history (for example, on floor reset or preference change).
  void reset() {
    _lastFlashEpochMs = null;
  }
}
