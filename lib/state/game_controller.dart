import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/android_game_service.dart';
import '../data/app_database.dart';
import '../data/journal_store.dart';
import '../data/save_portability_service.dart';
import '../domain/artifact.dart';
import '../domain/bignum.dart';
import '../domain/combat_engine.dart';
import '../domain/combat_state.dart';
import '../domain/currencies.dart';
import '../domain/formulas.dart';
import '../domain/gacha.dart';
import '../domain/grand_trial.dart';
import '../domain/offline_projection.dart';
import '../domain/path_id.dart';
import '../domain/scribe_profile.dart';

/// Compile-time QA/Developer flag (`--dart-define=ASPILOS_DEV=true`).
/// Tree-shaken out of release builds (`docs/SECURITY.md §1`).
const bool kAspilosDev = bool.fromEnvironment(
  'ASPILOS_DEV',
  defaultValue: false,
);

const int _kMaxAnomalyLogEntries = 50;
const Set<String> _kAllowedThemeModes = <String>{'light', 'dark', 'system'};

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Override appDatabaseProvider'),
);

final autoStartSimulationProvider = Provider<bool>((ref) => true);

/// Tests can override this to `true` to skip the splash loading transition.
final skipLoadingScreenProvider = Provider<bool>((ref) => false);

class GameUiState {
  const GameUiState({
    required this.isLoaded,
    required this.combat,
    this.pendingOfflineSummary,
    this.anomalyLog = const <String>[],
    this.lastTickDurationMs = 0,
    this.retryWhenReady = false,
    this.burstCharge = 0,
  });

  static const int maxBurstCharge = CombatEngine.maxBurstCharge;

  final bool isLoaded;
  final CombatState combat;
  final OfflineProjectionResult? pendingOfflineSummary;
  final List<String> anomalyLog;
  final int lastTickDurationMs;
  final bool retryWhenReady;
  final int burstCharge;

  bool get isBurstReady => burstCharge >= maxBurstCharge;

  GameUiState copyWith({
    bool? isLoaded,
    CombatState? combat,
    OfflineProjectionResult? pendingOfflineSummary,
    bool clearOfflineSummary = false,
    List<String>? anomalyLog,
    int? lastTickDurationMs,
    bool? retryWhenReady,
    int? burstCharge,
  }) {
    return GameUiState(
      isLoaded: isLoaded ?? this.isLoaded,
      combat: combat ?? this.combat,
      pendingOfflineSummary: clearOfflineSummary
          ? null
          : (pendingOfflineSummary ?? this.pendingOfflineSummary),
      anomalyLog: anomalyLog ?? this.anomalyLog,
      lastTickDurationMs: lastTickDurationMs ?? this.lastTickDurationMs,
      retryWhenReady:
          (retryWhenReady ?? this.retryWhenReady) &&
          CombatEngine.canRetryNextBoss(combat ?? this.combat),
      burstCharge: burstCharge ?? this.burstCharge,
    );
  }
}

final gameControllerProvider = NotifierProvider<GameController, GameUiState>(
  GameController.new,
);

/// Riverpod controller bridging the 20 Hz combat simulation to Drift persistence
/// and app lifecycle hooks (`specs.md §5.8–§5.9`).
class GameController extends Notifier<GameUiState> {
  Timer? _tickTimer;
  Timer? _flushTimer;
  Future<void>? _activeFlush;
  bool _pendingFlush = false;
  bool _disposed = false;
  AndroidPerformanceProfile _performanceProfile =
      AndroidPerformanceProfile.defaultProfile;

  AndroidPerformanceProfile get performanceProfile => _performanceProfile;

  @override
  GameUiState build() {
    _disposed = false;
    final gameService = ref.read(androidGameServiceProvider);
    gameService.setOnProfileChanged(_onPerformanceProfileChanged);
    ref.onDispose(() {
      _disposed = true;
      gameService.setOnProfileChanged(null);
      _stopTimers();
    });

    return GameUiState(isLoaded: false, combat: CombatState.initial());
  }

  /// Hydrates state from Drift, projects offline earnings up to [nowEpochMs],
  /// and starts the simulation + flush timers adapted to Android Game Mode.
  Future<void> initialize({int? nowEpochMs}) async {
    final gameService = ref.read(androidGameServiceProvider);
    unawaited(
      gameService.setGameState(
        isLoading: true,
        mode: AndroidGameStateMode.none,
      ),
    );
    final db = ref.read(appDatabaseProvider);
    await db.seedInitialData(nowEpochMs: nowEpochMs);
    if (_disposed) return;

    final hydrated = await _loadFromDatabase(db);
    if (_disposed) return;

    _performanceProfile = await gameService.getPerformanceProfile();
    if (_disposed) return;

    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;
    final applied = _applyOfflineProjection(
      hydrated.combat,
      nowEpochMs: now,
      dpsCachedOverride: hydrated.dpsCached,
      existingAnomalies: state.anomalyLog,
    );

    state = GameUiState(
      isLoaded: true,
      combat: applied.combat,
      pendingOfflineSummary: applied.summary,
      anomalyLog: applied.anomalies,
      lastTickDurationMs: 0,
    );

    if (applied.didMutate) {
      await flushToDatabase();
    }
    _startTimersIfEnabled();
    unawaited(
      gameService.setGameState(
        isLoading: false,
        mode: AndroidGameStateMode.gameplayInterruptible,
      ),
    );
  }

  Future<void> importWithRecovery(String json) async {
    final running = _tickTimer != null;
    _stopTimers();
    try {
      await flushToDatabase();
      if (_disposed) return;
      await SavePortabilityService.importSave(
        ref.read(appDatabaseProvider),
        json,
        keepBackup: true,
      );
      if (!_disposed) await reloadFromDatabase();
    } finally {
      if (running) _startTimersIfEnabled();
    }
  }

  /// Reloads state directly from Drift (e.g. after JSON save import) without
  /// re-applying offline progression deltas.
  Future<void> reloadFromDatabase() async {
    _stopTimers();
    final db = ref.read(appDatabaseProvider);
    final hydrated = await _loadFromDatabase(db);
    if (_disposed) return;

    state = state.copyWith(
      isLoaded: true,
      combat: hydrated.combat,
      clearOfflineSummary: true,
      retryWhenReady: false,
      burstCharge: 0,
      lastTickDurationMs: 0,
    );
    _startTimersIfEnabled();
  }

  /// Transactionally persists the in-memory `CombatState` snapshot to Drift.
  Future<void> flushToDatabase() async {
    if (_disposed || !state.isLoaded) return;
    if (_activeFlush != null) {
      _pendingFlush = true;
      await _activeFlush;
      return;
    }

    final completer = Completer<void>();
    _activeFlush = completer.future;
    try {
      do {
        _pendingFlush = false;
        await _writeSnapshotToDatabase();
      } while (_pendingFlush && !_disposed);
    } finally {
      _activeFlush = null;
      completer.complete();
    }
  }

  Future<void> _writeSnapshotToDatabase() async {
    if (_disposed || !state.isLoaded) return;
    final sw = Stopwatch()..start();
    final db = ref.read(appDatabaseProvider);
    final combat = state.combat;
    final dpsCached = CombatEngine.estimateEffectiveDps(combat);
    final farmFloor = isBossFloor(combat.currentFloor)
        ? math.max(1, combat.currentFloor - 1)
        : combat.currentFloor;
    final rawKillSec = dpsCached.isZero
        ? 2.0
        : math.max(kMinKillSeconds, mobHealth(farmFloor).ratioTo(dpsCached));
    final avgKillSec = (rawKillSec.isFinite && rawKillSec > 0.0)
        ? rawKillSec
        : 2.0;
    final expPerSec = mobExpDrop(farmFloor).scale(1.0 / avgKillSec);
    final epochMs = combat.lastEpochMs > 0
        ? combat.lastEpochMs
        : DateTime.now().toUtc().millisecondsSinceEpoch;

    await db.transaction(() async {
      await JournalStore.write(db, combat.journal);
      await (db.update(db.playerProfiles)..where((t) => t.id.equals(1))).write(
        PlayerProfilesCompanion(
          currentFloor: Value(combat.currentFloor),
          highestFloor: Value(combat.highestFloor),
          floorKills: Value(combat.floorKills),
          autoAdvance: Value(combat.autoAdvance),
          activePathId: Value(combat.activePath.id),
          lastEpochMs: Value(epochMs),
          dpsCachedMantissa: Value(dpsCached.mantissa),
          dpsCachedExponent: Value(dpsCached.exponent),
          expPerSecMantissa: Value(expPerSec.mantissa),
          expPerSecExponent: Value(expPerSec.exponent),
          avgKillSeconds: Value(avgKillSec),
          reduceFlash: Value(combat.reduceFlash),
          hapticsEnabled: Value(combat.hapticsEnabled),
          themeMode: Value(combat.themeMode),
          goldMantissa: Value(combat.gold.mantissa),
          goldExponent: Value(combat.gold.exponent),
          inkDustMantissa: Value(combat.inkDust.mantissa),
          inkDustExponent: Value(combat.inkDust.exponent),
          bossSeals: Value(combat.bossSeals),
          reforgeStones: Value(combat.reforgeStones),
          autoSalvageRarity: Value(combat.autoSalvageRarity),
          tutorialCompleted: Value(combat.tutorialCompleted),
          specialtyBuyMode: Value(combat.specialtyBuyMode.name),
          autoUpgradeArtifacts: Value(combat.autoUpgradeArtifacts),
          characterLevel: Value(combat.characterLevel),
          characterExpMantissa: Value(combat.characterExp.mantissa),
          characterExpExponent: Value(combat.characterExp.exponent),
          oracleInk: Value(combat.oracleInk),
          relicShards: Value(combat.relicShards),
          claimedPullMilestonesMask: Value(combat.claimedPullMilestonesMask),
        ),
      );

      for (final p in combat.paths.values) {
        await db
            .into(db.pathMasteries)
            .insertOnConflictUpdate(
              PathMasteriesCompanion.insert(
                pathId: p.pathId.id,
                currentLevel: Value(p.level),
                expMantissa: Value(p.exp.mantissa),
                expExponent: Value(p.exp.exponent),
                statLevel: Value(p.statLevel),
                isMastered: Value(p.isMastered),
                masteredAtEpochMs: Value(p.masteredAtEpochMs),
                isUnlocked: Value(p.isUnlocked),
                constellationLevel: Value(p.constellationLevel),
              ),
            );
      }

      for (final entry in combat.materials.entries) {
        await db
            .into(db.inventoryMaterials)
            .insertOnConflictUpdate(
              InventoryMaterialsCompanion.insert(
                materialId: entry.key,
                amountMantissa: Value(entry.value.mantissa),
                amountExponent: Value(entry.value.exponent),
              ),
            );
      }

      for (var i = 0; i < combat.sockets.length; i++) {
        await db
            .into(db.disciplineSockets)
            .insertOnConflictUpdate(
              DisciplineSocketsCompanion.insert(
                socketIndex: Value(i),
                equippedPathUltimate: Value(combat.sockets[i]?.id),
              ),
            );
      }

      for (final st in combat.strokes) {
        await db
            .into(db.equippedStrokes)
            .insertOnConflictUpdate(
              EquippedStrokesCompanion.insert(
                strokeId: st.strokeId,
                sourcePathId: st.sourcePath.id,
                drawOrder: st.drawOrder,
                isVisible: Value(st.isVisible),
              ),
            );
      }

      for (final entry in combat.baseStatLevels.entries) {
        await db
            .into(db.baseStatUpgrades)
            .insertOnConflictUpdate(
              BaseStatUpgradesCompanion.insert(
                statId: entry.key.id,
                level: Value(entry.value),
              ),
            );
      }

      for (final entry in combat.shrineLevels.entries) {
        await db
            .into(db.bossShrineUpgrades)
            .insertOnConflictUpdate(
              BossShrineUpgradesCompanion.insert(
                shrineId: entry.key.id,
                level: Value(entry.value),
              ),
            );
      }

      for (final banner in combat.gachaBanners.values) {
        await db
            .into(db.gachaBannerStates)
            .insertOnConflictUpdate(
              GachaBannerStatesCompanion.insert(
                bannerId: banner.bannerId.id,
                pityCount: Value(banner.pityCount),
                totalPulls: Value(banner.totalPulls),
                guaranteedFeatured: Value(banner.guaranteedFeatured),
              ),
            );
      }

      for (final trial in combat.grandTrials.values) {
        await db
            .into(db.grandTrials)
            .insertOnConflictUpdate(
              GrandTrialsCompanion.insert(
                trialId: trial.trialId.id,
                displayName: trial.trialId.displayName,
                highestTierCleared: Value(trial.highestTierCleared),
                bestDamageMantissa: Value(trial.bestDamage.mantissa),
                bestDamageExponent: Value(trial.bestDamage.exponent),
                fastestClearSeconds: Value(trial.fastestClearSeconds),
                firstClearedAt: Value(trial.firstClearedAt),
              ),
            );
      }

      final scribe = combat.scribeProfile;
      await db
          .into(db.scribeProfiles)
          .insertOnConflictUpdate(
            ScribeProfilesCompanion(
              id: const Value(1),
              username: Value(scribe.username),
              activeTitle: Value(scribe.activeTitle),
              hankoRadical: Value(scribe.hankoRadical),
              peakDpsMantissa: Value(scribe.peakDps.mantissa),
              peakDpsExponent: Value(scribe.peakDps.exponent),
            ),
          );

      for (final title in scribe.titles.values) {
        await db
            .into(db.scribeMilestoneTitles)
            .insertOnConflictUpdate(
              ScribeMilestoneTitlesCompanion.insert(
                titleKey: title.titleKey,
                displayTitle: title.displayTitle,
                isUnlocked: Value(title.isUnlocked),
                unlockedAt: Value(title.unlockedAt),
              ),
            );
      }

      await db.delete(db.artifactItems).go();
      final allArtifacts = <ArtifactItem>[
        ...combat.allEquippedArtifacts,
        ...combat.artifactBag,
      ];
      for (final art in allArtifacts) {
        await db
            .into(db.artifactItems)
            .insert(
              ArtifactItemsCompanion.insert(
                id: art.id,
                setPathId: art.setPath.id,
                slotId: art.slot.id,
                rarityId: art.rarity.id,
                itemFloor: art.itemFloor,
                enhanceLevel: Value(art.enhanceLevel),
                isLocked: Value(art.isLocked),
                equippedSlotId: Value(art.equippedSlot?.id),
                mainStatType: art.mainStat.type.id,
                mainStatValue: art.mainStat.value,
                substatsJson: jsonEncode(
                  art.substats.map((s) => s.toJson()).toList(growable: false),
                ),
                uniqueEffectId: Value(art.uniqueEffect?.id),
              ),
            );
      }
    });

    sw.stop();
    if (!_disposed && sw.elapsedMilliseconds > 100) {
      state = state.copyWith(
        anomalyLog: _appendAnomaly(
          state.anomalyLog,
          'db_flush_slow:${sw.elapsedMilliseconds}ms',
        ),
      );
    }
  }

  /// Handles `WidgetsBindingObserver.didChangeAppLifecycleState` transitions.
  Future<void> onAppLifecycleChanged(
    AppLifecycleState lifecycleState, {
    int? nowEpochMs,
  }) async {
    if (_disposed || !state.isLoaded) return;
    final now = nowEpochMs ?? DateTime.now().toUtc().millisecondsSinceEpoch;

    final gameService = ref.read(androidGameServiceProvider);
    switch (lifecycleState) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _stopTimers();
        unawaited(
          gameService.setGameState(
            isLoading: false,
            mode: AndroidGameStateMode.none,
          ),
        );
        state = state.copyWith(combat: state.combat.copyWith(lastEpochMs: now));
        await flushToDatabase();
      case AppLifecycleState.resumed:
        _performanceProfile = await gameService.getPerformanceProfile();
        if (_disposed) return;
        final applied = _applyOfflineProjection(
          state.combat,
          nowEpochMs: now,
          existingAnomalies: state.anomalyLog,
        );
        state = state.copyWith(
          combat: applied.combat,
          pendingOfflineSummary: applied.summary ?? state.pendingOfflineSummary,
          anomalyLog: applied.anomalies,
        );
        if (applied.didMutate) {
          await flushToDatabase();
        }
        _stopTimers();
        _startTimersIfEnabled();
        unawaited(
          gameService.setGameState(
            isLoading: false,
            mode: AndroidGameStateMode.gameplayInterruptible,
          ),
        );
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void switchPath(PathId targetPath) {
    final next = CombatEngine.switchPath(state.combat, targetPath);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void upgradeActiveStat(StatBuyMode mode) {
    final next = CombatEngine.upgradeActiveStat(state.combat, mode);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void upgradeBaseStat(BaseStatType stat) {
    final next = CombatEngine.upgradeBaseStat(state.combat, stat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void upgradeShrine(ShrineType shrine) {
    final next = CombatEngine.upgradeShrine(state.combat, shrine);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void saveBuild(String name) =>
      _commitPlayerAction(CombatEngine.saveBuild(state.combat, name));
  bool restoreBuild(String name) {
    final next = CombatEngine.restoreBuild(state.combat, name);
    if (next == null) return false;
    _commitPlayerAction(next);
    return true;
  }

  void toggleSound() {
    final c = state.combat;
    _commitPlayerAction(
      c.copyWith(journal: c.journal.settings(sound: !c.journal.sound)),
    );
  }

  void equipArtifact(String artifactId) {
    final next = CombatEngine.equipArtifact(state.combat, artifactId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void unequipArtifact(ArtifactSlot slot) {
    final next = CombatEngine.unequipArtifact(state.combat, slot);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void equipBestArtifacts() {
    final next = CombatEngine.equipBestArtifacts(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void enhanceArtifact(String artifactId) {
    final next = CombatEngine.enhanceArtifact(state.combat, artifactId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void reforgeArtifact(String artifactId) {
    final next = CombatEngine.reforgeArtifact(state.combat, artifactId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void toggleArtifactLock(String artifactId) {
    final next = CombatEngine.toggleArtifactLock(state.combat, artifactId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void salvageArtifact(String artifactId) {
    final next = CombatEngine.salvageArtifact(state.combat, artifactId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void salvageAllUnlocked() {
    final next = CombatEngine.salvageAllUnlocked(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void setAutoSalvageRarity(int tierIndex) {
    final next = CombatEngine.setAutoSalvageRarity(state.combat, tierIndex);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void setAutoUpgradeArtifacts(bool enabled) {
    final next = CombatEngine.setAutoUpgradeArtifacts(state.combat, enabled);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void setSpecialtyBuyMode(StatBuyMode mode) {
    final next = CombatEngine.setSpecialtyBuyMode(state.combat, mode);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void grantTutorialStarterArtifact() {
    final next = CombatEngine.grantTutorialStarterArtifact(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void completeTutorial() {
    final next = CombatEngine.completeTutorial(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void toggleAutoAdvance() {
    _commitPlayerAction(CombatEngine.toggleAutoAdvance(state.combat));
  }

  void toggleReadyRetry() {
    state = state.copyWith(retryWhenReady: !state.retryWhenReady);
  }

  void retryBoss() {
    final next = CombatEngine.retryBoss(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void equipSocket(int socketIndex, PathId? ultimate) {
    final next = CombatEngine.equipSocket(state.combat, socketIndex, ultimate);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void toggleStrokeVisibility(String strokeId) {
    final next = CombatEngine.toggleStrokeVisibility(state.combat, strokeId);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void moveStrokeOrder(String strokeId, int newOrder) {
    final next = CombatEngine.reorderStroke(state.combat, strokeId, newOrder);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void setReduceFlash(bool value) {
    if (state.combat.reduceFlash == value) return;
    _commitPlayerAction(state.combat.copyWith(reduceFlash: value));
  }

  void setHapticsEnabled(bool value) {
    if (state.combat.hapticsEnabled == value) return;
    _commitPlayerAction(state.combat.copyWith(hapticsEnabled: value));
  }

  void setThemeMode(String mode) {
    if (!_kAllowedThemeModes.contains(mode)) return;
    if (state.combat.themeMode == mode) return;
    _commitPlayerAction(state.combat.copyWith(themeMode: mode));
  }

  GachaPullBatchResult? pullMythBanner(int count) {
    final outcome = CombatEngine.pullMythBanner(state.combat, count);
    if (outcome.result == null) return null;
    _commitPlayerAction(outcome.state);
    return outcome.result;
  }

  GachaPullBatchResult? pullStandardBanner(int count) {
    final outcome = CombatEngine.pullStandardBanner(state.combat, count);
    if (outcome.result == null) return null;
    _commitPlayerAction(outcome.state);
    return outcome.result;
  }

  GachaPullBatchResult? pullArtifactBanner(int count) {
    final outcome = CombatEngine.pullArtifactBanner(state.combat, count);
    if (outcome.result == null) return null;
    _commitPlayerAction(outcome.state);
    return outcome.result;
  }

  void claimPullMilestone(int milestoneIndex) {
    final next = CombatEngine.claimPullMilestone(state.combat, milestoneIndex);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void dismissOfflineSummary() {
    if (state.pendingOfflineSummary == null) return;
    state = state.copyWith(clearOfflineSummary: true);
  }

  void startGrandTrial(GrandTrialId trialId) {
    final next = CombatEngine.startGrandTrial(state.combat, trialId);
    _commitPlayerAction(next);
  }

  void abandonGrandTrial() {
    final next = CombatEngine.abandonGrandTrial(state.combat);
    if (identical(next, state.combat)) return;
    _commitPlayerAction(next);
  }

  void dismissGrandTrialResult() {
    final next = CombatEngine.dismissGrandTrialResult(state.combat);
    if (identical(next, state.combat)) return;
    state = state.copyWith(combat: next);
  }

  void updateScribeProfile({
    String? username,
    String? activeTitle,
    String? hankoRadical,
  }) {
    final next = CombatEngine.updateScribeProfile(
      state.combat,
      username: username,
      activeTitle: activeTitle,
      hankoRadical: hankoRadical,
    );
    _commitPlayerAction(next);
  }

  // ---------------------------------------------------------------------------
  // Dev / QA helpers (stripped in release builds when ASPILOS_DEV=false)
  // ---------------------------------------------------------------------------

  void devInjectFloor(int floor) {
    if (!kAspilosDev) return;
    final target = math.max(1, floor);
    final updated = CombatEngine.spawnEnemyForFloor(
      state.combat.copyWith(
        currentFloor: target,
        highestFloor: math.max(state.combat.highestFloor, target),
        floorKills: 0,
      ),
      resetFloorTimers: true,
    );
    _commitPlayerAction(updated);
  }

  void devGrantMaterials(PathId path, BigNum amount) {
    if (!kAspilosDev) return;
    final updatedMaterials = Map<String, BigNum>.of(state.combat.materials);
    updatedMaterials[path.materialId] =
        (updatedMaterials[path.materialId] ?? BigNum.zero) + amount;
    _commitPlayerAction(
      state.combat.copyWith(
        materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
      ),
    );
  }

  void devSimulateOffline(Duration delta) {
    if (!kAspilosDev) return;
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    final simulatedLastEpoch = now - delta.inMilliseconds;
    final applied = _applyOfflineProjection(
      state.combat.copyWith(lastEpochMs: simulatedLastEpoch),
      nowEpochMs: now,
      existingAnomalies: state.anomalyLog,
    );
    state = state.copyWith(
      combat: applied.combat,
      pendingOfflineSummary: applied.summary,
      anomalyLog: applied.anomalies,
    );
    unawaited(flushToDatabase());
  }

  void _commitPlayerAction(CombatState nextCombat) {
    final now = DateTime.now().toUtc().millisecondsSinceEpoch;
    state = state.copyWith(combat: nextCombat.copyWith(lastEpochMs: now));
    unawaited(flushToDatabase());
  }

  void _onPerformanceProfileChanged(AndroidPerformanceProfile next) {
    if (_disposed) return;
    final cadenceChanged =
        _performanceProfile.shouldSaveBattery != next.shouldSaveBattery;
    _performanceProfile = next;
    if (cadenceChanged && _tickTimer != null) {
      _stopTimers();
      _startTimersIfEnabled();
    }
  }

  void _startTimersIfEnabled() {
    if (_disposed || !ref.read(autoStartSimulationProvider)) return;
    _tickTimer ??= Timer.periodic(
      _performanceProfile.simulationTickInterval,
      (_) => _onTick(),
    );
    _flushTimer ??= Timer.periodic(
      _performanceProfile.dbFlushInterval,
      (_) => unawaited(flushToDatabase()),
    );
  }

  void _stopTimers() {
    _tickTimer?.cancel();
    _tickTimer = null;
    _flushTimer?.cancel();
    _flushTimer = null;
  }

  void _onTick() {
    if (_disposed || !state.isLoaded) return;
    final sw = Stopwatch()..start();
    final step = CombatEngine.step(
      state.combat,
      state.burstCharge,
      dtSeconds: _performanceProfile.simulationTickDtSeconds,
      nowEpochMs: DateTime.now().toUtc().millisecondsSinceEpoch,
    );
    var nextCombat = step.state;
    var didMilestone = step.milestone;
    final nextBurst = step.charge;
    sw.stop();

    final tickMs = sw.elapsedMilliseconds;
    var anomalies = state.anomalyLog;
    if (tickMs > _performanceProfile.simulationTickInterval.inMilliseconds) {
      anomalies = _appendAnomaly(anomalies, 'tick_overrun:${tickMs}ms');
    }

    if (state.retryWhenReady && nextCombat.tickCount % 10 == 0) {
      final retried = CombatEngine.retryIfReady(nextCombat);
      if (!identical(retried, nextCombat)) didMilestone = true;
      nextCombat = retried;
    }
    state = state.copyWith(
      combat: nextCombat,
      anomalyLog: anomalies,
      lastTickDurationMs: tickMs,
      burstCharge: nextBurst.clamp(0, GameUiState.maxBurstCharge),
    );

    if (didMilestone) {
      unawaited(flushToDatabase());
    }
  }

  Future<({CombatState combat, BigNum? dpsCached})> _loadFromDatabase(
    AppDatabase db,
  ) async {
    final profile = await db.getProfile();
    final pathRows = await db.getAllPaths();
    final materialRows = await db.getAllMaterials();
    final socketRows = await db.getAllSockets();
    final strokeRows = await db.getAllStrokes();
    final baseStatRows = await db.getAllBaseStats();
    final shrineRows = await db.getAllShrines();
    final artifactRows = await db.getAllArtifactRows();
    final gachaRows = await db.getAllGachaBanners();
    final grandTrialRows = await db.getAllGrandTrials();
    final scribeProfileRow = await db.getScribeProfile();
    final scribeTitleRows = await db.getAllScribeTitles();

    final paths = <PathId, PathProgressState>{
      for (final p in PathId.values)
        p: PathProgressState(
          pathId: p,
          level: 1,
          exp: BigNum.zero,
          statLevel: 0,
          isMastered: false,
        ),
    };
    for (final row in pathRows) {
      final id = pathIdFromString(row.pathId);
      if (id == null) continue;
      paths[id] = PathProgressState(
        pathId: id,
        level: row.currentLevel.clamp(1, kMaxPathLevel),
        exp:
            BigNum.tryFromParts(row.expMantissa, row.expExponent) ??
            BigNum.zero,
        statLevel: math.max(0, row.statLevel),
        isMastered: row.isMastered,
        masteredAtEpochMs: row.masteredAtEpochMs,
        isUnlocked: row.isUnlocked,
        constellationLevel: row.constellationLevel.clamp(
          0,
          kMaxConstellationLevel,
        ),
      );
    }

    final gachaBanners = <GachaBannerId, GachaBannerState>{
      for (final b in GachaBannerId.values) b: GachaBannerState(bannerId: b),
    };
    for (final row in gachaRows) {
      final banner = gachaBannerIdFromString(row.bannerId);
      if (banner == null) continue;
      gachaBanners[banner] = GachaBannerState(
        bannerId: banner,
        pityCount: row.pityCount.clamp(0, kGachaHardPity),
        totalPulls: math.max(0, row.totalPulls),
        guaranteedFeatured: row.guaranteedFeatured,
      );
    }

    final materials = <String, BigNum>{
      for (final p in PathId.values) p.materialId: BigNum.zero,
    };
    for (final row in materialRows) {
      materials[row.materialId] =
          BigNum.tryFromParts(row.amountMantissa, row.amountExponent) ??
          BigNum.zero;
    }

    final sockets = List<PathId?>.filled(kDisciplineSocketCount, null);
    for (final row in socketRows) {
      if (row.socketIndex < 0 || row.socketIndex >= sockets.length) continue;
      final ult = row.equippedPathUltimate;
      sockets[row.socketIndex] = ult != null ? pathIdFromString(ult) : null;
    }

    final strokesById = <String, StrokeLayerState>{
      for (final p in PathId.values)
        p.strokeId: StrokeLayerState(
          strokeId: p.strokeId,
          sourcePath: p,
          drawOrder: p.defaultDrawOrder,
          isVisible: true,
        ),
    };
    for (final row in strokeRows) {
      final source = pathIdFromString(row.sourcePathId);
      if (source == null) continue;
      strokesById[row.strokeId] = StrokeLayerState(
        strokeId: row.strokeId,
        sourcePath: source,
        drawOrder: row.drawOrder,
        isVisible: row.isVisible,
      );
    }

    final baseStats = <BaseStatType, int>{
      for (final s in BaseStatType.values) s: 0,
    };
    for (final row in baseStatRows) {
      final stat = baseStatTypeFromString(row.statId);
      if (stat != null) {
        baseStats[stat] = math.max(0, row.level);
      }
    }

    final shrines = <ShrineType, int>{for (final s in ShrineType.values) s: 0};
    for (final row in shrineRows) {
      final shrine = shrineTypeFromString(row.shrineId);
      if (shrine != null) {
        shrines[shrine] = row.level.clamp(0, shrine.maxLevel);
      }
    }

    final equippedByPath = <PathId, Map<ArtifactSlot, ArtifactItem?>>{
      for (final path in PathId.values)
        path: <ArtifactSlot, ArtifactItem?>{
          for (final slot in ArtifactSlot.values) slot: null,
        },
    };
    final bag = <ArtifactItem>[];
    for (final row in artifactRows) {
      final parsedSubstats = <ArtifactStatRoll>[];
      try {
        final decoded = jsonDecode(row.substatsJson);
        if (decoded is List) {
          for (final entry in decoded) {
            if (entry is Map) {
              parsedSubstats.add(
                ArtifactStatRoll.fromJson(Map<String, dynamic>.from(entry)),
              );
            }
          }
        }
      } on FormatException catch (_) {
        // Ignore malformed historical substat JSON safely.
      }
      final equippedSlot = artifactSlotFromString(row.equippedSlotId);
      final rarity =
          artifactRarityFromString(row.rarityId) ?? ArtifactRarity.red;
      final item = ArtifactItem(
        id: row.id,
        setPath: pathIdFromString(row.setPathId) ?? PathId.warrior,
        slot: artifactSlotFromString(row.slotId) ?? ArtifactSlot.weapon,
        rarity: rarity,
        itemFloor: math.max(1, row.itemFloor),
        enhanceLevel: row.enhanceLevel.clamp(0, rarity.maxEnhanceLevel),
        isLocked: row.isLocked,
        equippedSlot: equippedSlot,
        mainStat: ArtifactStatRoll(
          type:
              artifactStatTypeFromString(row.mainStatType) ??
              ArtifactStatType.flatStrike,
          value: math.max(0.0, row.mainStatValue),
        ),
        substats: List<ArtifactStatRoll>.unmodifiable(parsedSubstats),
        uniqueEffect: uniqueEffectIdFromString(row.uniqueEffectId),
      );
      final classLoadout = equippedByPath[item.setPath]!;
      if (equippedSlot != null &&
          equippedSlot == item.slot &&
          classLoadout[equippedSlot] == null) {
        classLoadout[equippedSlot] = item;
      } else {
        bag.add(item.copyWith(clearEquippedSlot: true));
      }
    }

    final activePath = pathIdFromString(profile.activePathId) ?? PathId.warrior;
    final currentFloor = math.max(1, profile.currentFloor);
    final highestFloor = math.max(currentFloor, profile.highestFloor);
    final gold =
        BigNum.tryFromParts(profile.goldMantissa, profile.goldExponent) ??
        BigNum.zero;
    final inkDust =
        BigNum.tryFromParts(profile.inkDustMantissa, profile.inkDustExponent) ??
        BigNum.zero;

    final grandTrials = <GrandTrialId, GrandTrialRecordState>{
      for (final t in GrandTrialId.values) t: GrandTrialRecordState(trialId: t),
    };
    for (final row in grandTrialRows) {
      final id = grandTrialIdFromString(row.trialId);
      if (id == null) continue;
      grandTrials[id] = GrandTrialRecordState(
        trialId: id,
        highestTierCleared: math.max(0, row.highestTierCleared),
        bestDamage:
            BigNum.tryFromParts(
              row.bestDamageMantissa,
              row.bestDamageExponent,
            ) ??
            BigNum.zero,
        fastestClearSeconds: row.fastestClearSeconds,
        firstClearedAt: row.firstClearedAt,
      );
    }

    final scribeTitles = <String, ScribeTitleState>{
      for (final spec in kScribeTitleCatalog)
        spec.titleKey: ScribeTitleState(
          titleKey: spec.titleKey,
          displayTitle: spec.displayTitle,
          isUnlocked: spec.unlockedByDefault,
        ),
    };
    for (final row in scribeTitleRows) {
      scribeTitles[row.titleKey] = ScribeTitleState(
        titleKey: row.titleKey,
        displayTitle: row.displayTitle,
        isUnlocked: row.isUnlocked,
        unlockedAt: row.unlockedAt,
      );
    }

    final scribeProfile = ScribeProfileState(
      username: sanitizeScribeUsername(scribeProfileRow.username),
      activeTitle: scribeProfileRow.activeTitle.isEmpty
          ? 'The Spotless'
          : scribeProfileRow.activeTitle,
      hankoRadical: sanitizeHankoRadical(scribeProfileRow.hankoRadical),
      peakDps:
          BigNum.tryFromParts(
            scribeProfileRow.peakDpsMantissa,
            scribeProfileRow.peakDpsExponent,
          ) ??
          BigNum.zero,
      titles: Map<String, ScribeTitleState>.unmodifiable(scribeTitles),
    );

    final baseState = CombatState.initial(nowEpochMs: profile.lastEpochMs)
        .copyWith(
          currentFloor: currentFloor,
          highestFloor: highestFloor,
          floorKills: profile.floorKills.clamp(0, kKillsPerFloor - 1),
          autoAdvance: profile.autoAdvance,
          activePath: activePath,
          lastEpochMs: profile.lastEpochMs,
          paths: Map<PathId, PathProgressState>.unmodifiable(paths),
          materials: Map<String, BigNum>.unmodifiable(materials),
          sockets: List<PathId?>.unmodifiable(sockets),
          strokes: List<StrokeLayerState>.unmodifiable(strokesById.values),
          reduceFlash: profile.reduceFlash,
          hapticsEnabled: profile.hapticsEnabled,
          themeMode: _kAllowedThemeModes.contains(profile.themeMode)
              ? profile.themeMode
              : 'light',
          gold: gold,
          inkDust: inkDust,
          bossSeals: math.max(0, profile.bossSeals),
          reforgeStones: math.max(0, profile.reforgeStones),
          oracleInk: math.max(0, profile.oracleInk),
          relicShards: math.max(0, profile.relicShards),
          claimedPullMilestonesMask: math.max(
            0,
            profile.claimedPullMilestonesMask,
          ),
          gachaBanners: Map<GachaBannerId, GachaBannerState>.unmodifiable(
            gachaBanners,
          ),
          autoSalvageRarity: profile.autoSalvageRarity.clamp(-1, 9),
          autoUpgradeArtifacts: profile.autoUpgradeArtifacts,
          specialtyBuyMode:
              statBuyModeFromString(profile.specialtyBuyMode) ?? StatBuyMode.x1,
          tutorialCompleted: profile.tutorialCompleted,
          characterLevel: math.max(1, profile.characterLevel),
          characterExp:
              BigNum.tryFromParts(
                profile.characterExpMantissa,
                profile.characterExpExponent,
              ) ??
              BigNum.zero,
          baseStatLevels: Map<BaseStatType, int>.unmodifiable(baseStats),
          shrineLevels: Map<ShrineType, int>.unmodifiable(shrines),
          equippedArtifactsByPath:
              Map<PathId, Map<ArtifactSlot, ArtifactItem?>>.unmodifiable(
                <PathId, Map<ArtifactSlot, ArtifactItem?>>{
                  for (final entry in equippedByPath.entries)
                    entry.key: Map<ArtifactSlot, ArtifactItem?>.unmodifiable(
                      entry.value,
                    ),
                },
              ),
          artifactBag: List<ArtifactItem>.unmodifiable(bag),
          grandTrials: Map<GrandTrialId, GrandTrialRecordState>.unmodifiable(
            grandTrials,
          ),
          journal: await JournalStore.read(db),
          scribeProfile: scribeProfile,
        );

    final cachedDps = BigNum.tryFromParts(
      profile.dpsCachedMantissa,
      profile.dpsCachedExponent,
    );

    return (
      combat: CombatEngine.spawnEnemyForFloor(
        baseState,
        resetFloorTimers: true,
      ),
      dpsCached: (cachedDps != null && !cachedDps.isZero) ? cachedDps : null,
    );
  }

  ({
    CombatState combat,
    OfflineProjectionResult? summary,
    List<String> anomalies,
    bool didMutate,
  })
  _applyOfflineProjection(
    CombatState combat, {
    required int nowEpochMs,
    BigNum? dpsCachedOverride,
    required List<String> existingAnomalies,
  }) {
    final summaryStats = combat.statSummary;
    final dps = dpsCachedOverride ?? CombatEngine.estimateEffectiveDps(combat);
    final activeProgress = combat.activePathProgress;
    final result = OfflineProjectionService.project(
      OfflineProjectionInput(
        lastEpochMs: combat.lastEpochMs,
        nowEpochMs: nowEpochMs,
        currentFloor: combat.currentFloor,
        highestFloor: combat.highestFloor,
        floorKills: combat.floorKills,
        autoAdvance: combat.autoAdvance,
        dpsCached: dps,
        activePathLevel: activeProgress.level,
        activePathExp: activeProgress.exp,
        activePathMastered: activeProgress.isMastered,
        equippedUltimates: combat.equippedUltimates,
        armorShred: combat.armorShred,
        materialMultiplier: summaryStats.materialMultiplier,
        goldMultiplier: summaryStats.goldMultiplier,
        bossTimerSeconds: summaryStats.bossTimerSeconds,
        offlineCapSeconds: summaryStats.offlineCapSeconds,
      ),
    );

    var anomalies = existingAnomalies;
    final log = List<CombatLogEntry>.of(combat.combatLog);

    if (result.clockRollbackDetected) {
      anomalies = _appendAnomaly(
        anomalies,
        'clock_rollback:${combat.lastEpochMs}->$nowEpochMs',
      );
      log.add(
        CombatLogEntry(
          tag: LogTag.warning,
          message:
              '[!] Device clock rollback detected — offline gains clamped to 0',
          tick: combat.tickCount,
        ),
      );
      if (log.length > kMaxCombatLogEntries) {
        log.removeRange(0, log.length - kMaxCombatLogEntries);
      }
      return (
        combat: combat.copyWith(
          lastEpochMs: nowEpochMs,
          combatLog: List<CombatLogEntry>.unmodifiable(log),
        ),
        summary: result,
        anomalies: anomalies,
        didMutate: true,
      );
    }

    if (result.elapsedSeconds <= 0.0) {
      return (
        combat: combat.copyWith(lastEpochMs: nowEpochMs),
        summary: null,
        anomalies: anomalies,
        didMutate: false,
      );
    }

    final updatedMaterials = Map<String, BigNum>.of(combat.materials);
    final matId = combat.activePath.materialId;
    updatedMaterials[matId] =
        (updatedMaterials[matId] ?? BigNum.zero) + result.gainedMaterial;

    final updatedPaths = Map<PathId, PathProgressState>.of(combat.paths);
    updatedPaths[combat.activePath] = activeProgress.copyWith(
      level: result.newPathLevel,
      exp: result.newPathExp,
      isMastered: activeProgress.isMastered || result.newlyMastered,
      masteredAtEpochMs: result.newlyMastered
          ? nowEpochMs
          : activeProgress.masteredAtEpochMs,
    );

    final updatedCombat = CombatEngine.spawnEnemyForFloor(
      combat.copyWith(
        currentFloor: result.newFloor,
        highestFloor: result.newHighestFloor,
        floorKills: result.newFloorKills,
        autoAdvance: result.newAutoAdvance,
        lastEpochMs: nowEpochMs,
        gold: combat.gold + result.gainedGold,
        paths: Map<PathId, PathProgressState>.unmodifiable(updatedPaths),
        materials: Map<String, BigNum>.unmodifiable(updatedMaterials),
      ),
      resetFloorTimers: true,
    );

    return (
      combat: updatedCombat,
      summary: result.shouldShowModal ? result : null,
      anomalies: anomalies,
      didMutate: true,
    );
  }

  static List<String> _appendAnomaly(List<String> current, String entry) {
    final next = List<String>.of(current)..add(entry);
    if (next.length > _kMaxAnomalyLogEntries) {
      next.removeRange(0, next.length - _kMaxAnomalyLogEntries);
    }
    return List<String>.unmodifiable(next);
  }
}
