# BUILD ORDER: ÁSPILOS

## 1. Architecture Assessment

ÁSPILOS is a local-only Flutter mobile RPG with a clean 3-layer unidirectional architecture:
- **Domain / Math (`lib/domain/`):** Pure Dart `BigNum`, progression formulas, 6 Path definitions, combat simulation tick reducer, and offline projection calculator. Zero Flutter or SQLite imports — 100% deterministic and fast to test.
- **Data / Persistence (`lib/data/`):** Drift SQLite tables, DAOs, initial 6-Path seed migration, debounced flush coordinator, and checksummed JSON Export/Import serializer.
- **Presentation (`lib/ui/` & `lib/theme/`):** Riverpod `Notifier` bridging the 20 Hz timer to domain state, `AspilosColors` (`docs/PALETTE.md`), procedural `CustomPainter` canvas, monospaced telemetry feed, and bottom Docket controls.

## 2. Ground Rules for Every Phase

1. **Pure Domain First:** Never import `package:flutter` or `package:drift` into `lib/domain/`. All formulas in `specs.md §5.4` must be testable with `dart test`.
2. **No Per-Frame DB Writes:** All 20 Hz combat mutations happen in memory via Riverpod; Drift writes only occur on the flush triggers in `specs.md §5.9`.
3. **No Raw `double` for Progression:** Floors $> 5,000$ overflow `double` for `1.14^F`. Always compute HP, DPS, EXP, and material costs in `BigNum`.
4. **Strict Palette Allowlist:** Never hardcode hex values in widgets; consume `Theme.of(context).extension<AspilosColors>()!` (`docs/PALETTE.md §7`).
5. **Accessibility Built-In:** Every new interactive control must satisfy `docs/ACCESSIBILITY.md` (48×48 dp target, `Semantics`, `disableAnimations` check) before its PR merges.
6. **Pre-Commit Gate:** Every phase ends with `dart analyze`, `dart format --output=none --set-exit-if-changed .`, and `flutter test` passing with zero warnings.

## 3. Parallelizable Implementation Phases

### Phase 0: Project Scaffold & Theme Foundation
*Sequential bootstrap before parallel tracks unlock.*
- Initialize Flutter 3.x project (`flutter create`), add dependencies (`flutter_riverpod`, `drift`, `sqlite3_flutter_libs`, `path_provider`, `path`, `crypto`, `build_runner`, `drift_dev`).
- Bundle `JetBrains Mono` font weights (`Regular`, `Bold`) in `pubspec.yaml`.
- Implement `lib/theme/aspilos_colors.dart` (`docs/PALETTE.md §7`) and `lib/theme/aspilos_theme.dart`.
- **Exit Gate:** App boots to themed parchment scaffold; `flutter analyze` clean.

### Phase 1: Core Math & Local Persistence *(2 Parallel Tracks)*
- **Track 1A — Pure Math & Formulas (`lib/domain/`):**
  - `BigNum` (`+`, `-`, `*`, `/`, `pow`, `compareTo`, `normalize`, compact scientific formatting).
  - Progression equations (`HP(F)`, `Armor(F)`, `EXP(L)`, `Drop(F)`, `Cost(N)`, `Resonance(M)`).
  - Offline Projection Service (`Δt` UTC calculation, 12h cap, negative rollback defense, algebraic floor & boss DPS-check progression + boss-wall farming fallback).
- **Track 1B — Drift Database & Save Portability (`lib/data/`):**
  - `tables.dart` (`PlayerProfiles`, `PathMasteries`, `InventoryMaterials`, `DisciplineSockets`, `EquippedStrokes`).
  - `AppDatabase` with initial seed (6 Paths, 6 Materials, 5 Sockets, default Warrior active).
  - `SavePortabilityService` (JSON v1 export + SHA-256 checksum + transactional import validation).
- **Exit Gate:** Unit tests cover `BigNum` extremes ($10^{10000}$), offline rollback/cap, and real in-memory SQLite round-trip + corrupted JSON rejection.

### Phase 2: Combat Engine & 20 Hz Simulation *(Depends on Phase 1A)*
- Implement `PathCatalog` for all 6 launch Paths (basic attack profiles, scaled stats, Level 100 Ultimates, brush metadata).
- Implement `CombatTickEngine` (pure 50ms fixed-step reducer: regular 10-kill floor advance, Farm Lock, 30s boss countdown + fallback, DoT ticks, Cook cadence ramp, Scribe armor shred, Warrior 18% execute, Rogue 5th-hit 4x crit, Mage linear DoT ramp + 10% baseline burn, Blacksmith -20% cost / +35% drop).
- Wire `GameStateNotifier` (Riverpod) + 30s debounced Drift flush + `WidgetsBindingObserver` lifecycle hook.
- **Exit Gate:** Deterministic tick tests verify all 6 Paths, boss win/timeout fallback, socket unlock at Floors 100/200/300/400/500, and zero duplicate Ultimates.

### Phase 3: Procedural Canvas & Wardrobe *(Can run in parallel with Phase 2 once `PathCatalog` exists)*
- Build `StickmanPainter` (`CustomPainter`) with bounded procedural jitter (`±1.2 dp`), `1.5 dp → 4.0 dp` Lv. 1–100 stroke weight scaling, and enemy/boss ink silhouettes.
- Implement vector stroke renderers for all 6 Signature Brush Assets, respecting `EquippedStrokes.drawOrder` and `isVisible`.
- Implement throttled crit polarity flash ($\le 2\text{ Hz}$, 500 ms cooldown, suppressed when `reduceFlash` or `disableAnimations` is true).
- **Exit Gate:** Widget & golden tests verify Light/Dark polarity, Lv. 1 vs. Lv. 100 stroke thickness, wardrobe layer toggling, and 60 fps frame timing on profile build.

### Phase 4: Telemetry, Docket UI & Release Hardening *(Depends on Phases 2 & 3)*
- Build 40/20/40 main screen layout: Canvas + Boss Timer, JetBrains Mono Telemetry Combat Log, and Bottom Docket (Path EXP bar, `1x/10x/Max` Stat Upgrade button, Socket Tray, Path Switcher / Mastery Ledger, Layer Wardrobe modal, Settings + JSON Export/Import).
- Build Offline Earnings Summary modal (triggered on resume when $\Delta t \ge 30\text{s}$).
- Connect `HapticFeedback` (gated by `hapticsEnabled`) and `ASPILOS_DEV=true` QA overlay.
- Run full `docs/ACCESSIBILITY.md`, `docs/SECURITY.md`, and `docs/TESTING.md` verification gates.
- **Exit Gate:** Zero analyzer warnings, all automated test tiers pass, manual device checklists in `docs/TESTING.md` & `docs/RELEASE.md` signed off.

---

## v2.0 Expansion Build Order (Parallel Worktrees)

- **Wave 1 (3 Parallel Worktrees):**
  1. `v2-artifacts-domain`: `lib/domain/artifact.dart` (5-piece class sets, 10-tier ROYGBIV+W/B/Rainbow generator, `+0..+20` enhancer, salvage/reforge) & `lib/domain/currencies.dart` (5 Gold base stats, 5 Boss Seal shrines, `PlayerStatSummary`).
  2. `v2-brush-ui-kit`: `AspilosColors` 10-tier rarity tokens, `DryBrushFrame` / `BrushButton` (matching asymmetric sumi-e reference border), and custom hand-drawn vector `BrushIcon` suite.
  3. `v2-combat-vfx`: `FloatingDamageNumber` painter on enemy, per-class attack VFX, red enemy death flash + fade, and micro hit-shake.
- **Wave 2 (Integration, Persistence & Segregated Windows):**
  1. Drift `schemaVersion: 2` (`onUpgrade` v1→v2 migration), `SavePortabilityService` v2 (backward-compatible v1 import), `CombatEngine`/`OfflineProjectionService`/`GameController` v2 wiring.
  2. `AspilosLoadingScreen`, interactive 30s `TutorialOverlay` (+ Skip), 6 segregated bottom windows (`Upgrades`, `Equipment`, `Sockets`, `Paths`, `Wardrobe`, `Player Stats`), top currency + Settings bar, and full WCAG 2.1 AA + widget test gate.

---

## v2.5.0 Expansion Build Order (Parallel Worktrees)

- **Wave 1 (3 Parallel Tracks):**
  1. `v2.5-artifacts-and-economy`: Class-locked drops (`setPath = activePath`) & class-locked equipping, independent per-class 5-slot loadouts, `Equip Best`, `Auto Upgrade`, class-scoped `Auto Salvage`, and class-level unique resource scaling (`ClassLevelMatMult(L) = 1 + 0.03 * (L - 1)` in `PlayerStatSummary` / `OfflineProjectionService` / `StatsWindow`).
  2. `v2.5-class-vfx-and-palette`: `AspilosColors` 6 class accents + `enemyCritFlash` (`docs/PALETTE.md §1.5`), delete `_drawNormalStrikeArc`, render `_drawPathAttackVfx` in class color, replace full-arena crit border flash with enemy-only yellow silhouette flash, and add 6 class-unique crit animations.
  3. `v2.5-updates-option-c`: Integrate Shorebird OTA (`shorebird_code_push` + `shorebird.yaml`) and extend `UpdateService` for streaming GitHub Release `.apk` download with progress, mandatory `verifyApkSha256` verification, and Android `FileProvider` + `REQUEST_INSTALL_PACKAGES` install handoff.
- **Wave 2 (Persistence, UI Polish & Verification):**
  1. Drift `schemaVersion: 3` (`v2 → v3` migration for `specialtyBuyMode`, `autoUpgradeArtifacts`, and normalizing equipped artifacts into per-class loadouts) + `SavePortabilityService` v3 (backward-compatible v1/v2 import).
  2. `IndexedStack` window-tree preservation in `AspilosHomeScreen`, lifted Specialty buy mode (`1x`/`10x`/`MAX`) in `UpgradesWindow`, separated `EquipmentWindow` card/dialog hierarchy (5 per-slot sumi-e piece icons, larger bold Main Stat, smaller Substats, bottom actions footer, `Equip Best` / `Auto Upgrade` controls), and unified OTA + APK update controls in Settings.
  3. Full pre-commit & WCAG 2.1 AA verification gate (`dart format --output=none --set-exit-if-changed .`, `dart analyze --fatal-infos`, `flutter test`).
