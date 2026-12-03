# TESTING STRATEGY: ÁSPILOS

## 1. Pre-Commit Gate (Required Before Every Commit)

```bash
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
flutter test
```

All three commands must exit `0` with zero warnings or skipped tests.

## 2. Test Tiers

### Tier 1: Pure Dart Domain & Math Unit Tests (`test/domain/`)
Runs in milliseconds with zero Flutter bindings:
- `bignum_test.dart`: Normalization, zero handling, addition precision cutoff (`|e1 - e2| > 15`), multiplication/division, `pow` at Floor 10,000+ (no `double` overflow), `NaN`/`Infinity` rejection.
- `formulas_test.dart` & `currencies_test.dart`: `HP(F)`, `BossHP(F)`, `Armor(F)` cap at 60%, `EXP(L)` Lv. 1→100 sum ($\approx 2.05 \times 10^6$), `Drop(F, L)` with `ClassLevelMatMult(L) = 1 + 0.03 * (L - 1)`, `Cost(N)`, `Resonance(M)`, and `PlayerStatSummary`.
- `artifact_test.dart`: Class-locked drop generation (`setPath == activePath`) and equipping, independent per-class 5-slot loadouts, rarity tier substat counts, `Equip Best`, `Auto Upgrade`, and class-scoped `Auto Salvage` / bulk salvage.
- `combat_engine_test.dart`: Fixed 50ms tick determinism, 10-kill floor advance, Farm Lock, 30.0s boss win & timeout fallback (`F - 1`, `autoAdvance = false`), all 6 Path basic profiles & Ultimates (including Mage's 10% baseline burn on non-Mage Paths and Blacksmith's `-20%` cost / `+35%` drop), socket unlocks at Floors 100/200/300/400/500.
- `offline_projection_test.dart`: $\Delta t < 30\text{s}$ (no modal), normal projection, algebraic multi-floor & boss DPS-check progression, boss-wall fallback to `F - 1` continuous farming (`autoAdvance = false`), 12h–24h Shrine cap, negative $\Delta t$ clock rollback (zero gains, timestamp reset), Gold & class-level-scaled material parity.

### Tier 2: Real Local Database & Update Tests (`test/data/`)
Uses Drift's `NativeDatabase.memory()` (real SQLite engine, zero mocks):
- `database_test.dart`: Schema creation, 6-Path + 6-Material + 5-Socket seeding, debounced flush persistence, `PlayerProfiles` single-row invariant, and `v1 → v2 → v3` schema migrations (preserving `specialtyBuyMode`, `autoUpgradeArtifacts`, and normalizing per-class equipped loadouts).
- `save_portability_test.dart`: Full `schemaVersion: 3` export → wipe → import round-trip, backward-compatible `v1`/`v2` import, plus rejection tests for tampered SHA-256, `> 256 KB` payload, unknown `pathId`, duplicate Ultimates, locked socket equip, off-class equipped artifacts, and `NaN` mantissa.
- `update_service_test.dart`: Release metadata parsing, 6-hour cache TTL, streaming APK download progress, `SHA256SUMS.txt` match/mismatch abort + temp cleanup, and Shorebird OTA patch status transitions.

### Tier 3: Widget, Canvas & Accessibility Tests (`test/ui/`, `test/accessibility/`)
- `docket_widget_test.dart`: Path switching preserves progress & per-class gear loadout, `1x/10x/Max` Specialty buy mode persists across window switches (`IndexedStack`) and reloads, `EquipmentWindow` separated layout (slot icons, larger Main Stat, smaller Substats, bottom action footer, `Equip Best` / `Auto Upgrade`), Socket equip/unequip, Wardrobe visibility & reorder buttons, Offline Summary modal.
- `crit_flash_test.dart`: Verifies 500 ms cooldown ($\le 2\text{ Hz}$) under high-APS Rogue+Cook load, enemy-only yellow flash + class-unique crit VFX (no full-box strobe or generic attack curve), and complete suppression when `reduceFlash == true` or `MediaQuery.disableAnimations == true`.
- `a11y_guideline_test.dart`: `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline`, `textContrastGuideline` (Light & Dark themes including v2.5.0 class color tokens), and `TextScaler.linear(2.0)` overflow test on `360 × 640`.
- `canvas_golden_test.dart`: Golden snapshots of `StickmanPainter` at Lv. 1 (`1.5 dp`) vs. Lv. 100 (`4.0 dp`) and with all 6 Signature Brush layers toggled.

### Tier 4: Device Integration Tests (`integration_test/`)
Run on a connected Android/iOS device or emulator:
```bash
flutter test integration_test/app_lifecycle_test.dart
```
- Verifies app backgrounding (`paused`) flushes state to SQLite and resuming restores exact floor, kills, materials, and offline summary.

## 3. What Is Not Automated

The following require manual verification before release (see `docs/RELEASE.md` checklist):
- **Real-device 60 fps canvas smoothness:** Visual inspection of procedural jitter and `CustomPainter` frame raster times in Flutter DevTools Profile mode on a mid-range Android device and iOS device.
- **Screen-reader traversal feel:** Navigating the full combat screen, Path drawer, Socket tray, and Wardrobe using real **TalkBack** (Android) and **VoiceOver** (iOS).
- **Haptic feel:** Confirming `HapticFeedback.lightImpact` / `selectionClick` feels crisp on physical iOS Taptic Engine and Android vibration motors, and respects the in-app Haptics toggle.
- **OS-level app termination & reboot:** Force-swiping the app from Recents and rebooting the device to verify persisted SQLite state (including `specialtyBuyMode` and `autoUpgradeArtifacts`) survives cold restart without losing > 30s of progress.
- **Share sheet / Clipboard JSON export-import:** End-to-end copy/paste of a real exported save between two physical devices.
- **Hybrid in-app updates (Option C):** Real Android device test of a Shorebird OTA patch download + restart-to-apply, and a full GitHub Release APK download → SHA-256 verification → `FileProvider` system update prompt.
