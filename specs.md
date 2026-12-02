# TECHNICAL SPECIFICATION: ÁSPILOS

| Field | Value |
| :--- | :--- |
| **Project Name** | ÁSPILOS (*ἄσπιλος* — spotless, unblemished, stainless) |
| **Organization** | TBD (Owner-configured before store release; see `docs/RELEASE.md`) |
| **Target Platform** | Mobile (iOS 15+ / Android API 26+) |
| **Status** | Living Document / Single Source of Truth |
| **Version** | 2.0.0-SPEC |
| **Canonical Timezone Anchor** | UTC (`DateTime.now().toUtc().millisecondsSinceEpoch`) for all persisted timestamps and offline delta calculations |

---

## 1. Executive Summary

**Problem:** Traditional incremental mobile RPGs rely on punitive prestige resets, dead-end class trees, bloated multi-currency economies, and heavy sprite sheets or server-dependent loops that break offline.

**Core Architecture:** ÁSPILOS is an offline-first incremental mobile RPG built in Flutter (Dart 3.x) with Drift (SQLite) and Riverpod. A decoupled 20 Hz fixed-timestep simulation loop drives pure-DPS combat on a procedural `CustomPainter` sumi-e parchment canvas with floating damage numbers, per-class ink attack VFX, and red-flash enemy death dissolves. Progression combines **Modular Path Mastery**, a **5-Currency Economy**, and **5-Piece Class Equipment Sets**:
1. **Modular Path Mastery:** Level any **Path** (Vocation) from Lv. 1 to Lv. 100 using its dedicated floor-dropped resource. Mastery permanently awards **Global Resonance** (`1.25^M`), extracts the Path's **Ultimate Skill** into up to 5 **Discipline Sockets** (Floors 100–500), and unlocks its **Signature Brush Stroke**.
2. **5-Currency Economy:** **Gold** upgrades Universal Base Stats; **Class Unique Resources** upgrade each Class's Specialty; **Ink Dust** (from auto-salvaged equipment) enhances artifacts (`+0 → +20`); **Boss Seals** (`F % 10 == 0`) unlock permanent Account Shrines; **Reforge Stones** reroll substats/unique effects on White, Black, and Rainbow gear.
3. **5-Piece Class Equipment:** Genshin-style artifacts (*Blade/Brush, Inkstone, Hanko Seal, Scroll, Mantle*) across a **10-tier rarity ladder** (ROYGBIV → White → Black → Rainbow) with **2-pc & 4-pc class set bonuses + 5th flex off-piece slot**.
4. **Onboarding & Segregated Windows:** Launches with a sumi-e **Loading Screen** and interactive 30s **Tutorial** (skippable) into a real game HUD: Top currency/settings bar, Upper Combat Arena, and 6 segregated bottom windows (`Upgrades`, `Equipment`, `Sockets`, `Paths`, `Wardrobe`, `Player Stats`) rendered with **Dry-Brush Sumi-e Frames** and **Custom Hand-Drawn Vector Icons**.

**Key Resilience Guarantees:**
- **Zero-overflow arithmetic:** Custom normalized `BigNum` ($m \times 10^e$) avoids IEEE 754 overflow beyond $1.79 \times 10^{308}$.
- **Crash-safe local persistence:** In-memory Riverpod state flushes to Drift on a 30s debounce, milestone transitions, explicit user actions, and `AppLifecycleState.paused`/`detached`.
- **Bounded offline simulation:** Algebraic floor-by-floor projection on resume (capped at 12 hours / `43,200s`) that advances through regular floors and bosses as long as the DPS check passes, then camps and farms before the first unbeatable boss wall until login — with UTC rollback protection and zero frame-stepping lag.
- **Photosensitivity-safe visuals:** Monochrome high-contrast ink tokens ([docs/PALETTE.md](file:///c:/Projects/aspilos/docs/PALETTE.md)) with throttled critical-hit flashes ($\le 2\text{ Hz}$) and OS `disableAnimations` compliance.

---

## 2. Technology Stack & Infrastructure

| Layer | Technology / Service | Description & Purpose |
| :--- | :--- | :--- |
| **UI & Rendering** | Flutter (Dart 3.x) + `CustomPainter` | Cross-platform mobile UI and procedural Bezier sumi-e stickman/enemy rendering (no raster sprites). |
| **Typography** | JetBrains Mono (bundled asset) | Monospaced combat telemetry, timers, and `BigNum` readouts with tabular alignment. |
| **State & Simulation** | Riverpod (`flutter_riverpod`) | Reactive UI bindings and decoupled 20 Hz (`50 ms`) combat simulation `Notifier`. |
| **Local Database** | Drift (`drift` + `sqlite3`) | Compile-time verified, type-safe local SQLite persistence (`schemaVersion: 2` with non-destructive v1→v2 migration). |
| **Serialization & Save Export** | `dart:convert` + `crypto` (SHA-256) | Versioned JSON save export/import with integrity checksum validation. |
| **Haptics & Accessibility** | `HapticFeedback` + `Semantics` | Tactile upgrade feedback, screen-reader labels, and `MediaQuery.disableAnimations` respect. |
| **Backend / Updates** | Public GitHub Releases (`kur0gir1/aspilos`) | Core gameplay is 100% offline-first with no backend/auth/telemetry; optional read-only HTTPS check against GitHub Releases API powers in-app update prompts + SHA-256 APK verification. |

---

## 3. User Roles & Feature Specifications

```text
ÁSPILOS User Contexts
├── Player (Default — Offline Local User)
│   ├── Combat & Floor Loop (20 Hz auto-combat, 10-kill floor advance, 30s boss trials, Farm Lock)
│   ├── Path Progression (6 Launch Paths, free switching, Lv. 100 mastery, persistent stat upgrades)
│   ├── Discipline Socket Matrix (5 milestone-unlocked Ultimate slots, free reconfiguration)
│   ├── Layer Wardrobe (Independent brush-stroke toggles & draw ordering)
│   └── Settings & Save Portability (Reduce Flash, Haptics, Dark/Light Ink polarity, JSON Export/Import)
└── Developer / QA (Compile-Time Flag: `--dart-define=ASPILOS_DEV=true`)
    ├── Floor / Level / Material Injector
    ├── Offline Delta Simulator (test Δt edge cases & clock rollback)
    └── Live Performance & BigNum Diagnostic Overlay
```

### 3.1 Player Capabilities
1. **Active Combat & Floor Control:** View 20 Hz procedural combat, toggle **Auto-Advance** vs. **Farm Floor**, and trigger **Retry Boss** on any boss floor ($F \bmod 10 = 0$) after a timeout fallback.
2. **Free Path Switching:** Switch between any of the 6 Paths at any time with zero currency cost. Partial levels, EXP, and stat upgrade levels persist permanently per Path. Mastered Paths (Lv. 100) remain selectable for their basic attack profile and dedicated material drops.
3. **Permanent Stat Upgrades:** Spend a Path's dedicated material to level that Path's signature stat (`1x`, `10x`, or `Max` affordable buy toggle). Stat levels never reset on Path change or boss fallback.
4. **Discipline Socket Loadout:** Equip/unequip any unlocked Ultimate into unlocked sockets (up to 5) at zero cost. No duplicate Ultimate may be equipped in two sockets simultaneously.
5. **Layer Wardrobe:** Independently toggle visibility and draw order of mastered Signature Brush Strokes without altering equipped Ultimates.
6. **Accessibility & Preferences:** Toggle **Reduce Flash** (disables crit inversion flash; also auto-enabled when OS `disableAnimations` is true), **Haptics**, and **Ink Polarity** (Light Parchment default / Dark Sumi).
7. **Save Portability:** Export the full SQLite state to a versioned, checksummed JSON payload (clipboard/share sheet) and import a validated JSON save with explicit overwrite confirmation.

### 3.2 Developer / QA Capabilities (`ASPILOS_DEV=true` only)
1. Stripped from release builds via `const bool.fromEnvironment('ASPILOS_DEV')`.
2. Provides deterministic floor jumps, material grants, simulated offline resume ($\Delta t$ positive, capped, and negative rollback), and a 20 Hz tick-drift monitor.

---

## 4. Data Architecture & Schemas

### 4.1 Remote Database Schema
**None in v1.** ÁSPILOS is strictly local-only. All game state lives in the device's Drift SQLite database.

### 4.2 Local Database Schema (Drift — `lib/data/tables.dart`)

> **Schema Design Notes (v2.0):**
> - **Schema Version:** Drift `schemaVersion = 2` (adds Gold, Ink Dust, Boss Seals, Reforge Stones, Auto-Salvage, Tutorial flag, `ArtifactItems`, `BaseStatUpgrades`, `BossShrineUpgrades` cleanly via `onUpgrade`).
> - **BigNum columns:** Stored as `(real mantissa, int exponent)` pairs, normalized on write (`1.0 <= m < 10.0`, or `m == 0.0 && e == 0`).
> - **Single-row profile:** `PlayerProfiles` enforces `id = 1` for the active save slot.

```dart
import 'package:drift/drift.dart';

/// Single-row global progression & offline projection cache (id = 1).
class PlayerProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  IntColumn get currentFloor => integer().withDefault(const Constant(1))();
  IntColumn get highestFloor => integer().withDefault(const Constant(1))();
  IntColumn get floorKills => integer().withDefault(const Constant(0))(); // 0..9 on regular floors
  BoolColumn get autoAdvance => boolean().withDefault(const Constant(true))();
  TextColumn get activePathId => text().withDefault(const Constant('warrior'))();
  IntColumn get lastEpochMs => integer()(); // UTC epoch ms
  // Cached rates for algebraic offline projection on resume
  RealColumn get dpsCachedMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get dpsCachedExponent => integer().withDefault(const Constant(0))();
  RealColumn get expPerSecMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get expPerSecExponent => integer().withDefault(const Constant(0))();
  RealColumn get avgKillSeconds => real().withDefault(const Constant(2.0))();
  // User preferences
  BoolColumn get reduceFlash => boolean().withDefault(const Constant(false))();
  BoolColumn get hapticsEnabled => boolean().withDefault(const Constant(true))();
  TextColumn get themeMode => text().withDefault(const Constant('light'))(); // 'light' | 'dark' | 'system'

  @override
  Set<Column> get primaryKey => {id};
}

/// Mastered and in-progress Paths (seeded with all 6 launch Paths).
class PathMasteries extends Table {
  TextColumn get pathId => text()(); // 'warrior' | 'mage' | 'rogue' | 'scribe' | 'cook' | 'blacksmith'
  IntColumn get currentLevel => integer().withDefault(const Constant(1))(); // 1..100
  RealColumn get expMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get expExponent => integer().withDefault(const Constant(0))();
  IntColumn get statLevel => integer().withDefault(const Constant(0))(); // Permanent stat upgrade N >= 0
  BoolColumn get isMastered => boolean().withDefault(const Constant(false))();
  IntColumn get masteredAtEpochMs => integer().nullable()(); // UTC epoch ms

  @override
  Set<Column> get primaryKey => {pathId};
}

/// Dedicated Path material stockpiles (1:1 with Path).
class InventoryMaterials extends Table {
  TextColumn get materialId => text()(); // 'iron_shavings' | 'lampblack_soot' | 'graphite_dust' | 'oak_gall_ink' | 'coarse_salt' | 'coal_cinders'
  RealColumn get amountMantissa => real().withDefault(const Constant(0.0))();
  IntColumn get amountExponent => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {materialId};
}

/// Discipline Sockets (5 rows, socketIndex 0..4).
class DisciplineSockets extends Table {
  IntColumn get socketIndex => integer()(); // 0..4
  TextColumn get equippedPathUltimate => text().nullable()(); // pathId or null

  @override
  Set<Column> get primaryKey => {socketIndex};
}

/// Stickman visual layer wardrobe.
class EquippedStrokes extends Table {
  TextColumn get strokeId => text()(); // e.g. 'stroke_warrior_greatsword'
  TextColumn get sourcePathId => text()();
  IntColumn get drawOrder => integer()(); // Lower draws behind higher
  BoolColumn get isVisible => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {strokeId};
}
```

### 4.3 JSON Save Export Schema (v2 — Backward-Compatible v1 Import)
```json
{
  "schemaVersion": 2,
  "exportedAtEpochMs": 1764681600000,
  "checksumSha256": "<hex-sha256-of-canonical-payload>",
  "payload": {
    "profile": { "...PlayerProfiles row (includes Gold, InkDust, BossSeals, ReforgeStones, autoSalvageRarity, tutorialCompleted)..." },
    "paths": [ "...6 PathMasteries rows..." ],
    "materials": [ "...6 InventoryMaterials rows..." ],
    "sockets": [ "...5 DisciplineSockets rows..." ],
    "strokes": [ "...6 EquippedStrokes rows..." ],
    "artifacts": [ "...ArtifactItems rows (equipped + bag)..." ],
    "baseStats": [ "...5 BaseStatUpgrades rows..." ],
    "shrines": [ "...5 BossShrineUpgrades rows..." ]
  }
}
```

---

## 5. Technical Workflows & Mathematical Models

### 5.1 Core Game Loop
```text
                         ┌───────────────────────────────┐
                         │      SELECT ACTIVE PATH       │
                         │  (Switch freely at any time)  │
                         └───────────────┬───────────────┘
                                         │
                                         ▼
                         ┌───────────────────────────────┐
                         │       AUTOMATED COMBAT        │
                         │    (20 Hz Simulation Loop)    │
                         └───────┬───────────────┬───────┘
                                 │               │
                     Regular Mob │               │ Boss Encounter (F % 10 == 0)
                     (Pure DPS)  ▼               ▼ (Strict 30.0s Timer)
                         ┌──────────────┐ ┌──────────────┐
                         │ Defeat Mob   │ │ Timer Check  │
                         │ Drops Mat &  │ └──┬────────┬──┘
                         │ Path EXP     │    │ Pass   │ Fail
                         └──────┬───────┘    ▼        ▼
                                │        Advance   Fall Back
                                ▼        F + 1     F - 1
                         ┌──────────────┐          (Auto-Advance OFF;
                         │ 10 Kills &   │           "Retry Boss" ready)
                         │ Auto-Advance?│
                         └──┬────────┬──┘
                            │ Yes    │ No (Farm)
                            ▼        ▼
                         Advance   Continue
                         F + 1     Floor F
                                │
                                ▼
                         ┌───────────────────────────────┐
                         │   ACTIVE PATH REACHES LV. 100 │
                         │         (Mastery Cap)         │
                         └───────────────┬───────────────┘
                                         │
                                         ▼
                         ┌───────────────────────────────┐
                         │       MASTERY UNLOCKED        │
                         │  • Stack Global Resonance     │
                         │  • Unlock Path Ultimate Skill │
                         │  • Unlock Signature Brush     │
                         │  • Path remains playable      │
                         └───────────────────────────────┘
```

### 5.2 Pure DPS Combat & Floor Advancement
- **Zero Player HP:** The stickman takes no damage and cannot die; combat is strictly an offensive DPS trial.
- **Regular Floors ($F \bmod 10 \ne 0$):** Continuous stream of ink-silhouette enemies with zero spawn delay. Each kill increments `floorKills`. At `floorKills == 10`:
  - If `autoAdvance == true`, advance to `F + 1` and reset `floorKills = 0`.
  - If `autoAdvance == false` (Farm Floor mode), stay on `F` and reset `floorKills = 0` continuously.
- **Boss Floors ($F \bmod 10 = 0$):**
  - Spawns an elite boss with $10\times$ standard floor HP and a strict **30.0-second** countdown timer.
  - **Victory:** Boss HP reaches `0` within 30.0s → advance to `F + 1`, update `highestFloor`, trigger immediate Drift flush if milestone crossed.
  - **Failure:** Timer hits `0.0s` → fall back to `F - 1`, set `autoAdvance = false`, and expose the **Retry Boss** toggle.

### 5.3 BigNum Representation
$$\text{Value} = m \times 10^e \quad \text{where } 1.0 \le m < 10.0 \text{ and } e \in \mathbb{Z}$$
- **Zero:** Strictly `m = 0.0, e = 0`. Negative values are clamped to zero in all progression/inventory operations.
- **Addition Precision Boundary:** If $|e_1 - e_2| > 15$, return the larger operand unchanged.
- **Invariant Checks:** `BigNum.normalize()` rejects `NaN` and `Infinity` (throws in debug; clamps to zero and logs anomaly in release).

### 5.4 Progression Equations & Base Constants

| Metric | Formula | Constants & Notes |
| :--- | :--- | :--- |
| **Mob Health** | $\text{HP}(F) = 100 \times 1.14^F \times F^{1.25}$ | $F \ge 1$. Evaluated in `BigNum` to avoid overflow past $F \approx 5200$. |
| **Boss Health** | $\text{HP}_{\text{Boss}}(F) = \text{HP}(F) \times 10$ | Triggered when $F \bmod 10 = 0$. |
| **Boss Armor Mitigation** | $\text{Armor}(F) = \min\left(0.60,\ 0.05 \times \lfloor F / 50 \rfloor\right)$ | Bosses reduce incoming non-DoT damage by $\text{Armor}(F)$; eroded by Scribe's Armor Shred stat. |
| **Path EXP Required** | $\text{EXP}(L) = 50 \times 1.085^L$ | $L \in [1..99]$ to reach $L+1$. Total Lv. 1→100 $\approx 2.05 \times 10^6$. |
| **Mob EXP Drop** | $\text{EXP}_{\text{drop}}(F) = 12 \times F^{1.10}$ | Bosses grant $5\times \text{EXP}_{\text{drop}}(F)$. Overflow EXP at Lv. 100 is discarded. |
| **Material Drop** | $\text{Drop}(F) = \max\left(1, \left\lfloor \frac{F^{0.95}}{3} \right\rfloor\right) \times \text{MatMult}$ | Drops the active Path's dedicated material. Bosses drop $5\times$. |
| **Stat Upgrade Cost** | $\text{Cost}(N) = \text{BaseCost} \times 1.12^N \times \text{CostMult}$ | $\text{BaseCost} = 5$ dedicated materials. $N \ge 0$ persists permanently per Path. |
| **Global Resonance** | $\text{Resonance} = 1.25^M$ | $M \in [0..6]$ unique Paths at Lv. 100. |
| **Path Level-Up Growth** | $+\text{3.0 Strike},\ +0.005\text{ APS},\ +0.05\%\text{ Crit},\ +0.01\times\text{ CritMult}$ per level-up | Accumulated permanently across all Paths (`totalPathLevelUps = sum(level - 1)`, max `594`). Switching Paths never removes earned level-up base stats. |
| **Base Combat Profile** | $\text{BaseStrike} = 15,\ \text{BaseAPS} = 1.0/\text{s},\ \text{BaseCrit} = 10\%\text{ at }2.0\times$ | Modified by Path level-ups, Gold Base Stats, active Path specialty ($N$), Artifacts, Shrines, and Ultimates. |
| **Effective DPS** | $\text{DPS} = \left(\text{BaseStrike} + \sum \text{StatBuffs}\right) \times \text{APS} \times \text{CritEV} \times \prod \text{UltMults} \times \text{Resonance}$ | Evaluated continuously on each 50ms tick. |

### 5.5 The Six Launch Paths

| # | Path | Dedicated Material | Scaled Stat (per Level $N$) | Basic Attack Profile | Mastered Ultimate (Lv. 100) | Signature Brush Asset |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **Warrior** | Iron Shavings | Flat Physical Strike (`+8 × 1.04^N` base strike) | Single-target heavy cleave | **Executioner's Weight:** Instantly slays any enemy or boss below 18% max HP. | Broad jagged greatsword across back |
| 2 | **Mage** | Lampblack Soot | DoT Tick Frequency (`+0.15 ticks/s` per $N$) | Ink burns dealing continuous DoT ticks | **Cataclysmic Resonance:** Amplifies all active DoT damage by `+2.5x` per second of unbroken combat (linear ramp `1 + 2.5t`, resets on floor change). Grants a 10% base Ink Burn on hit if active Path is non-Mage. | Three orbital black ink orbs above head |
| 3 | **Rogue** | Graphite Dust | Critical Multiplier (`+0.15x` crit mult per $N$) | Rapid twin incisions (`1.4x` base APS) | **Serrated Flurry:** Every 5th hit is a guaranteed critical strike dealing `4.0x` normal crit damage. | Flowing ragged ink scarf |
| 4 | **Scribe** | Oak Gall Ink | Boss Armor Shred (`-1.5%` boss armor per $N$, floor `0%`) | Carves ink runes eroding target defenses | **Palimpsest Scrape:** Reduces boss maximum HP by a flat 25% at encounter start. | Long calligraphy brush with ink drips |
| 5 | **Cook** | Coarse Salt | Attack Cadence Ramp (`+1.2%` APS ramp per hit, cap `+200%`) | Rhythm strikes accelerating over time | **Rush Hour Surge:** Grants `+75%` attack speed for the first 12.0s of every boss encounter. | Cross-hatched apron & notched cleaver |
| 6 | **Blacksmith** | Coal Cinders | Material Extraction (`+4%` material drops per $N$) | Concussive strikes with minor armor crack | **Masterwork Alloy:** Reduces all material upgrade costs across all Paths by 20% (`CostMult = 0.80`) and grants `+35%` global material drops. | Heavy horned iron pauldrons |

### 5.6 Discipline Socket Matrix
- **Unlock Schedule (based on `highestFloor`):**
  - Socket 1: Floor 100 | Socket 2: Floor 200 | Socket 3: Floor 300 | Socket 4: Floor 400 | Socket 5: Floor 500
- **Build Freedom Rules:** Free reconfiguration anytime; no duplicate Ultimates; all equipped Ultimates operate simultaneously and combine multiplicatively.

### 5.7 Visual Canvas, Dry-Brush UI & Combat Animations (v2.0)
- **Game HUD Layout:**
  - **Top Bar:** 5-currency strip with custom hand-drawn icons (`Gold`, active `Class Resource`, `Ink Dust`, `Boss Seals`, `Reforge Stones`), Floor/Boss badge, and top-right `Settings` icon button.
  - **Upper Combat Arena (~42%):** `StickmanPainter` canvas with floating damage numbers directly above the enemy (no scrolling text log), red-flash enemy death fade (`0.25s`), per-class sumi-e attack VFX, micro hit-shake, and compact Farm Lock / Retry Boss controls.
  - **Lower Segregated Windows (~46%) + 6-Icon Bottom Nav Bar (~12%):** `Upgrades` | `Equipment` | `Sockets` | `Paths` | `Wardrobe` | `Player Stats`, all framed with asymmetric rough dry-brush ink borders (`DryBrushFrame`) and custom hand-drawn vector icons (`BrushIcon`).
- **Onboarding:** Starts on a sumi-e **Loading Screen** (`assets/branding/splash_mark.png`), then enters an interactive 4-step **Tutorial** (first hit → Gold Base Strike upgrade → first Red Artifact equip → explore windows) with a `SKIP TUTORIAL` option.
- **Line Weight Progression:** Core stickman stroke widens linearly from `1.5 dp` (Lv. 1) to `4.0 dp` (Lv. 100) of the active Path.
- **Photosensitivity & Motion Safety:** Crit flash throttled to $\le 2\text{ Hz}$ (`500 ms` cooldown); jitter, hit-shake, prismatic rainbow sweep, and crit flashes respect `reduceFlash` and `MediaQuery.disableAnimations`.

### 5.10 5-Currency Economy, 5-Piece Class Equipment & Shrines (v2.0)
- **5 Currencies:**
  1. **Gold:** Dropped by all mobs/bosses; upgrades 5 Universal Base Stats (`Base Strike`, `Attack Speed`, `Crit Chance`, `Crit Multiplier`, `Gold Gain`).
  2. **Class Unique Resources:** Upgrade each Path's Specialty Stat.
  3. **Ink Dust:** Gained from salvaging / auto-salvaging gear; enhances artifacts `+0 → +20`.
  4. **Boss Seals:** Dropped exclusively by bosses (`F % 10 == 0`); upgrades 5 permanent Account Shrines (`Artifact Drop Rate`, `Boss Timer +1s..+15s`, `Offline Cap 12h → 24h`, `Gold Multiplier`, `Salvage Yield`).
  5. **Reforge Stones:** Dropped by bosses & Violet+ salvages; rerolls substats or unique effects on White/Black/Rainbow gear.
- **5-Piece Class Equipment (100-Slot Bag + Auto-Salvage Filter):**
  - **5 Slots:** `Blade/Brush` (Flat Strike), `Inkstone` (Strike %), `Hanko Seal` (APS % / Crit Chance %), `Scroll` (Crit Mult % / Boss Damage %), `Mantle` (Gold % / Material % / Artifact Drop %).
  - **6 Class Sets (2-pc & 4-pc bonuses + 5th flex off-piece slot):** Warrior (*Iron Ledger*), Mage (*Lampblack Tome*), Rogue (*Graphite Shroud*), Scribe (*Palimpsest Folio*), Cook (*Salt & Cleaver*), Blacksmith (*Forge Cinders*).
  - **10-Tier Rarity Ladder (`docs/PALETTE.md §1.4`):**
    1. Red (F1+, `1.0x`, 1 sub) → 2. Orange (F15+, `1.3x`, 1 sub) → 3. Yellow (F35+, `1.7x`, 2 subs) → 4. Green (F60+, `2.2x`, 2 subs) → 5. Blue (F90+, `2.9x`, 3 subs) → 6. Indigo (F130+, `3.8x`, 3 subs) → 7. Violet (F180+, `5.0x`, 4 subs) → 8. **White** (F250+, `7.0x`, 4 subs + 1 Unique Effect) → 9. **Black** (F350+, `10.0x`, 4 subs + 1 Amplified Mythic Effect) → 10. **Rainbow** (F500+, `15.0x`, 4 subs + Prismatic Effect scaling with Mastered Paths `M`).

### 5.8 Offline Progress Projection & Clock Integrity
On app resume (`AppLifecycleState.resumed`):
1. Compute raw delta in UTC: $\Delta t_{\text{raw}} = (\text{nowUtcMs} - \text{lastEpochMs}) / 1000$.
2. **Clock Tamper Defense:** If $\Delta t_{\text{raw}} < 0$, set $\Delta t = 0$, award zero offline gains, log a local clock-rollback notice, and reset `lastEpochMs = nowUtcMs`. (Never mix boot-relative monotonic uptime with UTC epoch.)
3. **Offline Cap:** $\Delta t_{\text{rem}} = \min(\Delta t_{\text{raw}},\ 43200)$ (12 hours). Requires $\Delta t_{\text{rem}} \ge 30\text{s}$ to display the Offline Earnings modal.
4. **Algebraic Floor & Boss Progression Loop** (zero frame-stepping; runs in $< 1\text{ ms}$ because $\text{HP}(F)$ grows exponentially by $1.14^F$):
   - While $\Delta t_{\text{rem}} > 0$ and `autoAdvance == true`:
     - **Regular Floor ($F \bmod 10 \ne 0$):**
       - Effective kill time $t_{\text{kill}}(F) = \max\left(0.25,\ \frac{\text{HP}(F)}{\text{DPS}_{\text{cached}}}\right)$.
       - Kills needed to clear floor: $k_{\text{need}} = 10 - \text{floorKills}$.
       - Time to clear floor: $t_{\text{clear}} = k_{\text{need}} \times t_{\text{kill}}(F)$.
       - If $\Delta t_{\text{rem}} \ge t_{\text{clear}}$: award $k_{\text{need}}$ kills' materials ($\times 0.25$ offline factor) and EXP ($\times 0.50$), subtract $t_{\text{clear}}$ from $\Delta t_{\text{rem}}$, set `currentFloor = F + 1`, `floorKills = 0`, update `highestFloor`, and continue.
       - Else: award $\lfloor \Delta t_{\text{rem}} / t_{\text{kill}}(F) \rfloor$ kills on floor $F$, update `floorKills`, set $\Delta t_{\text{rem}} = 0$, and stop.
     - **Boss Floor ($F \bmod 10 = 0$):**
       - Compute effective boss HP $\text{HP}_{\text{eff}}$ (applying Scribe's `-25%` and Warrior's `18%` execute if equipped) and boss DPS (applying boss armor mitigation and Cook's `+75%` 12s surge if equipped).
       - Boss clear time $t_{\text{boss}} = \text{HP}_{\text{eff}} / \text{DPS}_{\text{boss}}$.
       - **DPS Check Passes ($t_{\text{boss}} \le 30.0\text{s}$) and $\Delta t_{\text{rem}} \ge t_{\text{boss}}$:** Award boss drops ($5\times$ mat $\times 0.25$, $5\times$ EXP $\times 0.50$), subtract $t_{\text{boss}}$ from $\Delta t_{\text{rem}}$, advance to `F + 1`, update `highestFloor`, and continue.
       - **DPS Check Fails ($t_{\text{boss}} > 30.0\text{s}$):** The boss wall is reached. Fall back to `F - 1` (preceding regular floor), set `autoAdvance = false` (leaving **Retry Boss** ready on login), and break into continuous farming for all remaining $\Delta t_{\text{rem}}$.
   - **Continuous Farming Fallback (when `autoAdvance == false` or after hitting a boss wall):**
     $$\text{Gained Material} += \left\lfloor \frac{\Delta t_{\text{rem}}}{t_{\text{kill}}(F)} \times \text{Drop}(F) \times 0.25 \right\rfloor$$
     $$\text{Gained Path EXP} += \text{EXPPerSecond}_{\text{cached}}(F) \times 0.50 \times \Delta t_{\text{rem}}$$
   - *(All gained Path EXP is applied to the active Path up to Level 100 mastery; offline kills also award Gold scaled by `0.25 × GoldMult` and respect the Offline Cap Shrine extending the 12h cap up to 24h.)*

### 5.9 Persistence Flush Cadence
State lives in Riverpod memory during 20 Hz ticks and flushes transactionally to Drift on:
1. Periodic 30-second debounce timer.
2. Milestone floor crossings (Floors 100, 200, 300, 400, 500) and Path Level 100 mastery.
3. Explicit player actions (Path switch, stat purchase, socket swap, wardrobe toggle, settings change).
4. `WidgetsBindingObserver.didChangeAppLifecycleState` transitioning to `paused` or `detached`.

---

## 6. Edge Cases, Risks & Mitigations

| Edge Case / Risk | Impact | Mitigation |
| :--- | :--- | :--- |
| **Device clock moved backward** | Negative $\Delta t$ could subtract materials or corrupt timestamps. | Clamp $\Delta t = 0$, zero offline rewards, reset `lastEpochMs = nowUtcMs`, show non-punitive notice. |
| **App killed mid-boss fight** | Stale boss timer or half-dead boss on reopen. | Boss encounters do not persist mid-fight; reopening on a boss floor starts a fresh 30.0s encounter. |
| **BigNum `NaN` / `Infinity` / negative underflow** | Corrupted save or infinite DPS. | `BigNum.normalize()` validates finiteness; inventory subtraction floors at zero and rejects unaffordable spends before mutating state. |
| **Rapid-tap stat purchase race** | Double-spend or UI jank. | Synchronous in-memory Riverpod validation before deducting material; debounced DB write. |
| **20 Hz simulation tick drift / frame drop** | Boss timer feels unfair or stalls on low-end phones. | Accumulator clamps `dt` per tick to max `250 ms` (5 ticks); boss timer uses fixed simulation ticks, not wall-clock drift. |
| **Crit flash photosensitivity (WCAG 2.3.1)** | Rogue + Cook high APS triggers $>3$ flashes/sec. | Hard 500 ms cooldown ($\le 2\text{ Hz}$), scoped to canvas/crit badge (no full-screen strobe), respects `reduceFlash` & OS `disableAnimations`. |
| **High-floor overflow (`currentFloor`)** | Dart 64-bit `int` handles floors up to $9 \times 10^{18}$; `1.14^F` overflows `double` at $F \approx 5400$. | Compute `1.14^F` via `BigNum.pow()` (log10 decomposition), never raw `math.pow(1.14, F)`. |
| **Corrupted / tampered JSON import** | Broken schema or crash on load. | Validate `schemaVersion`, SHA-256 checksum, enum allowlists, finite `BigNum` bounds, and apply inside a single Drift transaction (rollback on error). |

---

## 7. Security / Access Control Blueprint

- **Trust Model:** Single-player, local-only app with no accounts, no cloud backend, and no competitive leaderboards in v1.
- **Save Integrity:** JSON exports include a `checksumSha256` over canonicalized JSON payload to detect accidental truncation/corruption during copy-paste.
- **Import Hardening:** Reject payloads $> 256\text{ KB}$, unknown `schemaVersion`, invalid `pathId`/`materialId`, duplicate Ultimates in `DisciplineSockets`, or non-finite `BigNum` values.
- **Debug Strip:** Dev/QA tools gated strictly behind `const bool.fromEnvironment('ASPILOS_DEV') == true` so release builds contain zero cheat endpoints.
- **Server-Enforced Invariants:** `N/A` in v1 (see `docs/SECURITY.md` for full threat model).

---

## 8. Analytics & Metrics

No third-party analytics or tracking SDKs are bundled in v1. Local-only operational telemetry is tracked in memory/UI for player visibility and QA diagnostics:
- **Player-Facing KPIs:** Live DPS, Effective Kill Rate (`kills/min`), Active Path EXP/sec & ETA to Lv. 100, Highest Floor, Mastered Paths (`M / 6`).
- **QA Anomaly Flags (Dev Mode):** 20 Hz tick overrun count (`tickMs > 50ms`), `BigNum` normalization clamp events, clock-rollback count, Drift flush duration (`> 100ms` warning).

---

## 9. Core Reports & Exports

| Report / Export | Trigger & Format | Contents & Grouping | Access Control |
| :--- | :--- | :--- | :--- |
| **Offline Earnings Summary** | Modal on resume when $\Delta t \ge 30\text{s}$ | Elapsed time (capped at 12h), Active Path, Gained Material, Gained Path EXP, Level-ups triggered, Clock-tamper notice (if any). | Local player only |
| **Path Mastery Ledger** | Path Drawer tab (in-app table) | All 6 Paths grouped by status (`Mastered` / `In Progress` / `Untouched`), Level `X/100`, Stat Level `N`, Material stockpile, Ultimate & Brush unlock status. | Local player only |
| **JSON Save Export** | Settings → Export Save (UTF-8 JSON via clipboard/share) | Full `schemaVersion: 1` snapshot + `checksumSha256`. | Local player only; explicit confirmation required on Import |

---

## 10. Implementation Roadmap & Milestones

Detailed parallelizable tasks and phase gates live in [docs/BUILD_ORDER.md](file:///c:/Projects/aspilos/docs/BUILD_ORDER.md).

| Phase | Milestone | Core Deliverables | Exit Gate |
| :--- | :--- | :--- | :--- |
| **Phase 1** | Core Math & Persistence | Pure-Dart `BigNum` (with `pow`), Drift tables/migrations, 6-Path seed, UTC Offline Projection service, JSON Export/Import. | 100% unit tests pass on `BigNum`, offline cap/rollback, and real SQLite round-trip. |
| **Phase 2** | Combat Engine & Loop | 20 Hz Riverpod simulation notifier, 10-kill floor advance + Farm Lock, 30s boss timer + fallback, all 6 Path mechanics & Ultimates. | Deterministic simulation tests pass for all 6 Paths, Boss pass/fail, and Socket synergies. |
| **Phase 3** | Procedural Canvas Engine | `StickmanPainter` + bounded jitter, Lv. 1–100 line-weight scaling, 6 vector Signature Brush assets, Wardrobe layering. | 60 fps frame budget verified; golden/widget tests for canvas & wardrobe toggles. |
| **Phase 4** | Telemetry, Docket & Polish | Monochrome theme (`docs/PALETTE.md`), JetBrains Mono combat log, throttled crit flash + Reduce Flash, Socket tray, Haptics, In-App GitHub Release Updater, Accessibility audit. | All `docs/TESTING.md` and `docs/ACCESSIBILITY.md` checks pass; ready for `docs/RELEASE.md`. |
