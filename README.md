# ÁSPILOS

> *ἄσπιλος* — spotless, unblemished, stainless.

**ÁSPILOS** is an offline-first, monochromatic incremental mobile RPG built with **Flutter (Dart 3.x)**, **Drift (SQLite)**, and **Riverpod**. Combat runs on a decoupled 20 Hz fixed-timestep simulation loop rendered as procedural sumi-e ink strokes (`CustomPainter`) on digital parchment — no raster character sprites, no prestige resets, and no Gold bloat.

## Core Pillars
- **Modular Path Mastery:** Level any of the 6 launch Paths (*Warrior, Mage, Rogue, Scribe, Cook, Blacksmith*) to Level 100 using its dedicated floor-dropped material. Switch Paths freely at any time with permanent stat levels; mastered Paths unlock **Global Resonance** (`1.25^M`), an equippable **Ultimate Skill**, and a toggleable **Signature Brush Stroke**.
- **Discipline Socket Matrix:** Unlock up to 5 free-to-swap Ultimate slots at **Floors 100, 200, 300, 400, and 500**.
- **Offline Boss Progression:** Algebraic resume projection (12h cap, UTC rollback protection) advances through regular floors and 30s bosses while cached DPS passes the check, then camps before the first unbeatable boss wall to farm until login.
- **In-App GitHub Releases:** Public repository with automated CI secret/code checks and tag-triggered GitHub Releases (`SHA256SUMS.txt` verified in-app).

## Documentation Map
- **[specs.md](specs.md)** — Single source of truth: math (`BigNum`), 6 Paths, Drift schema, offline boss projection, JSON save portability.
- **[docs/PALETTE.md](docs/PALETTE.md)** — Measured WCAG 2.1 monochrome colour tokens & $\le 2\text{ Hz}$ crit-flash rules.
- **[docs/BUILD_ORDER.md](docs/BUILD_ORDER.md)** — Phase 0–4 parallelizable implementation roadmap.
- **[docs/ACCESSIBILITY.md](docs/ACCESSIBILITY.md)** — WCAG 2.1 AA checklists, reduced-motion guards, and screen-reader conventions.
- **[docs/SECURITY.md](docs/SECURITY.md)** — Public-repo secret hygiene, JSON import validation, and SHA-256 update verification.
- **[docs/TESTING.md](docs/TESTING.md)** — Pre-commit gate and 4 automated test tiers.
- **[docs/RELEASE.md](docs/RELEASE.md)** — GitHub Releases pipeline and owner-only signing setup.

## Assets
- `assets/icon/app_icon.png` & `assets/icon/app_icon_foreground.png` — Sumi-e enso app icon (`#000000` on `#F5F4F0`).
- `assets/branding/splash_mark.png` — Monochrome splash emblem.
- `assets/fonts/JetBrainsMono-{Regular,Bold}.ttf` — Bundled monospaced telemetry typography.
