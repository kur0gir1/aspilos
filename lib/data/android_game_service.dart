import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show immutable, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android Game Mode reported by `android.app.GameManager` (API 31+).
enum AndroidGameMode {
  unsupported,
  standard,
  performance,
  battery;

  static AndroidGameMode fromWire(String? raw) {
    return switch (raw) {
      'standard' => AndroidGameMode.standard,
      'performance' => AndroidGameMode.performance,
      'battery' => AndroidGameMode.battery,
      _ => AndroidGameMode.unsupported,
    };
  }
}

/// Android Game State reported to `GameManager.setGameState` (API 33+).
enum AndroidGameStateMode {
  none('none'),
  gameplayInterruptible('gameplay_interruptible'),
  gameplayUninterruptible('gameplay_uninterruptible'),
  content('content');

  const AndroidGameStateMode(this.wireValue);
  final String wireValue;
}

/// Snapshot of Android Game Mode and `PowerManager` thermal status.
@immutable
class AndroidPerformanceProfile {
  const AndroidPerformanceProfile({
    this.gameMode = AndroidGameMode.unsupported,
    this.thermalStatus = 0,
    this.isThermallyThrottled = false,
  });

  static const AndroidPerformanceProfile defaultProfile =
      AndroidPerformanceProfile();

  final AndroidGameMode gameMode;
  final int thermalStatus;
  final bool isThermallyThrottled;

  /// True when Android Battery Game Mode or moderate+ thermal throttling is active.
  bool get shouldSaveBattery =>
      gameMode == AndroidGameMode.battery || isThermallyThrottled;

  /// 10 Hz under battery/thermal pressure, 20 Hz otherwise.
  Duration get simulationTickInterval => shouldSaveBattery
      ? const Duration(milliseconds: 100)
      : const Duration(milliseconds: 50);

  /// Deterministic simulation step matching [simulationTickInterval].
  double get simulationTickDtSeconds => shouldSaveBattery ? 0.10 : 0.05;

  /// Halves periodic SQLite flash wakeups under battery/thermal pressure.
  Duration get dbFlushInterval => shouldSaveBattery
      ? const Duration(seconds: 60)
      : const Duration(seconds: 30);

  factory AndroidPerformanceProfile.fromMap(Map<Object?, Object?>? raw) {
    if (raw == null) return defaultProfile;
    final mode = AndroidGameMode.fromWire(raw['gameMode'] as String?);
    final thermal = (raw['thermalStatus'] as num?)?.toInt() ?? 0;
    final throttled = raw['isThermallyThrottled'] as bool? ?? false;
    return AndroidPerformanceProfile(
      gameMode: mode,
      thermalStatus: thermal,
      isThermallyThrottled: throttled,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AndroidPerformanceProfile &&
            other.gameMode == gameMode &&
            other.thermalStatus == thermalStatus &&
            other.isThermallyThrottled == isThermallyThrottled);
  }

  @override
  int get hashCode =>
      Object.hash(gameMode, thermalStatus, isThermallyThrottled);
}

abstract class AndroidGameService {
  Future<AndroidPerformanceProfile> getPerformanceProfile();
  Future<void> setGameState({
    required bool isLoading,
    required AndroidGameStateMode mode,
  });
  void setOnProfileChanged(
    void Function(AndroidPerformanceProfile profile)? listener,
  );
}

class PlatformAndroidGameService implements AndroidGameService {
  PlatformAndroidGameService({MethodChannel? channel})
    : _channel =
          channel ?? const MethodChannel('dev.kurogiri.aspilos/android_game');

  final MethodChannel _channel;
  void Function(AndroidPerformanceProfile profile)? _listener;
  bool _handlerInstalled = false;

  bool get _isAndroid => !kIsWeb && Platform.isAndroid;

  @override
  Future<AndroidPerformanceProfile> getPerformanceProfile() async {
    if (!_isAndroid) return AndroidPerformanceProfile.defaultProfile;
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>(
        'getPerformanceProfile',
      );
      return AndroidPerformanceProfile.fromMap(raw);
    } on MissingPluginException {
      return AndroidPerformanceProfile.defaultProfile;
    } on PlatformException {
      return AndroidPerformanceProfile.defaultProfile;
    }
  }

  @override
  Future<void> setGameState({
    required bool isLoading,
    required AndroidGameStateMode mode,
  }) async {
    if (!_isAndroid) return;
    try {
      await _channel.invokeMethod<void>('setGameState', <String, Object>{
        'isLoading': isLoading,
        'mode': mode.wireValue,
      });
    } on MissingPluginException {
      // Safe no-op in tests or unsupported embeddings.
    } on PlatformException {
      // Ignore OEM/ROM-specific failures safely.
    }
  }

  @override
  void setOnProfileChanged(
    void Function(AndroidPerformanceProfile profile)? listener,
  ) {
    _listener = listener;
    if (!_isAndroid) return;
    if (listener == null) {
      if (_handlerInstalled) {
        _channel.setMethodCallHandler(null);
        _handlerInstalled = false;
      }
      return;
    }
    if (!_handlerInstalled) {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onPerformanceProfileChanged') {
          final args = call.arguments as Map<Object?, Object?>?;
          _listener?.call(AndroidPerformanceProfile.fromMap(args));
        }
      });
      _handlerInstalled = true;
    }
  }
}

final androidGameServiceProvider = Provider<AndroidGameService>(
  (ref) => PlatformAndroidGameService(),
);
