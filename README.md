# ÁSPILOS

> *ἄσπιλος* — spotless, unblemished, stainless.

**ÁSPILOS** *(v2.5.0)* is an offline-first incremental mobile RPG built with **Flutter (Dart 3.x)**, **Drift (SQLite)**, and **Riverpod**. Combat runs on a decoupled 20 Hz fixed-timestep simulation loop rendered as procedural sumi-e ink strokes (`CustomPainter`) on digital parchment with per-class accent colors, unique class attack & crit animations, and enemy-only yellow crit flashes — no raster character sprites, no prestige resets, and no Gold bloat.

## Core Pillars
- **Modular Path Mastery:** Level any of the 6 launch Paths (*Warrior, Mage, Rogue, Scribe, Cook, Blacksmith*) to Level 100 using its dedicated floor-dropped material (scaling with active Path level). Switch Paths freely at any time with permanent stat levels and persistent UI buy-mode state; mastered Paths unlock **Global Resonance** (`1.25^M`), an equippable **Ultimate Skill**, and a toggleable **Signature Brush Stroke**.
- **Class-Locked 5-Piece Equipment:** Independent 5-slot loadouts per class with class-locked drops, **Equip Best**, **Auto Upgrade**, **Auto Salvage**, per-slot sumi-e piece icons, and separated main-stat / substat card layout.
- **Discipline Socket Matrix:** Unlock up to 5 free-to-swap Ultimate slots at **Floors 100, 200, 300, 400, and 500**.
- **Offline Boss Progression:** Algebraic resume projection (12h–24h Shrine cap, UTC rollback protection) advances through regular floors and 30s bosses while cached DPS passes the check, then camps before the first unbeatable boss wall to farm until login.
- **Hybrid In-App Updates:** Routine Dart/UI updates deliver seamlessly via **Shorebird OTA** patches, with in-app **GitHub Releases** APK download + `SHA256SUMS.txt` verification + Android installer handoff for native upgrades.

## Documentation Map
- **[specs.md](specs.md)** — Single source of truth (`v2.5.0-SPEC`): math (`BigNum`), 6 Paths, Drift `schemaVersion: 3`, class-locked loadouts, offline boss projection, JSON save portability.
- **[docs/PALETTE.md](docs/PALETTE.md)** — Measured WCAG 2.1 sumi-e, rarity, class accent, and enemy-only crit flash tokens ($\le 2\text{ Hz}$).
- **[docs/BUILD_ORDER.md](docs/BUILD_ORDER.md)** — Parallelizable implementation roadmap (v1 → v2.0 → v2.5.0).
- **[docs/ACCESSIBILITY.md](docs/ACCESSIBILITY.md)** — WCAG 2.1 AA checklists, reduced-motion guards, and screen-reader conventions.
- **[docs/SECURITY.md](docs/SECURITY.md)** — Public-repo secret hygiene, JSON import validation, and OTA/SHA-256 update verification.
- **[docs/TESTING.md](docs/TESTING.md)** — Pre-commit gate and 4 automated test tiers.
- **[docs/RELEASE.md](docs/RELEASE.md)** — Hybrid Shorebird OTA + GitHub Releases pipeline and owner-only signing setup.

## Assets
- `assets/icon/app_icon.png` & `assets/icon/app_icon_foreground.png` — Sumi-e enso app icon (`#000000` on `#F5F4F0`).
- `assets/branding/splash_mark.png` — Monochrome splash emblem.
- `assets/fonts/JetBrainsMono-{Regular,Bold}.ttf` — Bundled monospaced telemetry typography.

## License
Licensed under the [MIT License](LICENSE).
