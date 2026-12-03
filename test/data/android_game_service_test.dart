import 'package:aspilos/data/android_game_service.dart';
import 'package:aspilos/data/app_database.dart';
import 'package:aspilos/state/game_controller.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAndroidGameService implements AndroidGameService {
  AndroidPerformanceProfile profile = const AndroidPerformanceProfile(
    gameMode: AndroidGameMode.standard,
  );
  final List<({bool isLoading, AndroidGameStateMode mode})> reportedStates =
      <({bool isLoading, AndroidGameStateMode mode})>[];
  void Function(AndroidPerformanceProfile profile)? _listener;

  @override
  Future<AndroidPerformanceProfile> getPerformanceProfile() async => profile;

  @override
  Future<void> setGameState({
    required bool isLoading,
    required AndroidGameStateMode mode,
  }) async {
    reportedStates.add((isLoading: isLoading, mode: mode));
  }

  @override
  void setOnProfileChanged(
    void Function(AndroidPerformanceProfile profile)? listener,
  ) {
    _listener = listener;
  }

  void pushProfile(AndroidPerformanceProfile next) {
    profile = next;
    _listener?.call(next);
  }
}

void main() {
  group('AndroidPerformanceProfile', () {
    test('parses game modes and selects battery/thermal cadence', () {
      final standard = AndroidPerformanceProfile.fromMap(const {
        'gameMode': 'standard',
        'thermalStatus': 0,
        'isThermallyThrottled': false,
      });
      expect(standard.shouldSaveBattery, isFalse);
      expect(standard.simulationTickInterval, const Duration(milliseconds: 50));
      expect(standard.simulationTickDtSeconds, 0.05);
      expect(standard.dbFlushInterval, const Duration(seconds: 30));

      final battery = AndroidPerformanceProfile.fromMap(const {
        'gameMode': 'battery',
        'thermalStatus': 0,
        'isThermallyThrottled': false,
      });
      expect(battery.shouldSaveBattery, isTrue);
      expect(battery.simulationTickInterval, const Duration(milliseconds: 100));
      expect(battery.simulationTickDtSeconds, 0.10);
      expect(battery.dbFlushInterval, const Duration(seconds: 60));

      final throttledPerf = AndroidPerformanceProfile.fromMap(const {
        'gameMode': 'performance',
        'thermalStatus': 2,
        'isThermallyThrottled': true,
      });
      expect(throttledPerf.gameMode, AndroidGameMode.performance);
      expect(throttledPerf.shouldSaveBattery, isTrue);
      expect(
        throttledPerf.simulationTickInterval,
        const Duration(milliseconds: 100),
      );
    });
  });

  group('GameController Android Game Mode integration', () {
    test(
      'reports loading/gameplay states and reacts to thermal/mode changes',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final fakeGameService = _FakeAndroidGameService();

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            autoStartSimulationProvider.overrideWithValue(false),
            androidGameServiceProvider.overrideWithValue(fakeGameService),
          ],
        );
        addTearDown(container.dispose);

        final controller = container.read(gameControllerProvider.notifier);
        await controller.initialize(nowEpochMs: 1_700_000_000_000);

        expect(fakeGameService.reportedStates, [
          (isLoading: true, mode: AndroidGameStateMode.none),
          (isLoading: false, mode: AndroidGameStateMode.gameplayInterruptible),
        ]);
        expect(controller.performanceProfile.shouldSaveBattery, isFalse);

        // Live thermal throttle push updates controller profile immediately.
        fakeGameService.pushProfile(
          const AndroidPerformanceProfile(
            gameMode: AndroidGameMode.performance,
            thermalStatus: 3,
            isThermallyThrottled: true,
          ),
        );
        expect(controller.performanceProfile.shouldSaveBattery, isTrue);

        // Lifecycle pause -> none; resume re-queries profile -> gameplayInterruptible.
        fakeGameService.profile = const AndroidPerformanceProfile(
          gameMode: AndroidGameMode.performance,
          thermalStatus: 0,
          isThermallyThrottled: false,
        );
        await controller.onAppLifecycleChanged(
          AppLifecycleState.paused,
          nowEpochMs: 1_700_000_010_000,
        );
        await controller.onAppLifecycleChanged(
          AppLifecycleState.resumed,
          nowEpochMs: 1_700_000_020_000,
        );

        expect(controller.performanceProfile.shouldSaveBattery, isFalse);
        expect(fakeGameService.reportedStates.skip(2).toList(), [
          (isLoading: false, mode: AndroidGameStateMode.none),
          (isLoading: false, mode: AndroidGameStateMode.gameplayInterruptible),
        ]);
      },
    );
  });
}
