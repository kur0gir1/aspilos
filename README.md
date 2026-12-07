# ÁSPILOS

> *ἄσπιλος* — spotless, unblemished, stainless.

**ÁSPILOS** is an incremental mobile RPG built with **Flutter (Dart 3.x)**, **Drift (SQLite)**, and **Riverpod**. Combat runs on a decoupled 20 Hz fixed-timestep simulation loop rendered as procedural sumi-e ink strokes (`CustomPainter`) on digital parchment with per-class accent colors, unique class attack & crit animations, live receding skill/socket cooldown bars, and enemy-only yellow crit flashes — no raster character sprites and no prestige resets.

## Core Pillars
- **16 Modular Paths & Ink Imprints (`I0`–`I6`):** Master 12 Standard Paths (*Warrior, Mage, Rogue, Scribe, Cook, Blacksmith, Archer, Monk, Alchemist, Puppeteer, Merchant, Astronomer*) and 4 Mythic Paths (*Musashi, Arthur, Sun Wukong, Joan*) to Level 100 using each Path's dedicated floor-dropped material. Switch Paths freely at any time; mastered Paths unlock **Global Resonance** (`1.45^M`), an equippable **Ultimate Skill**, and a toggleable **Signature Brush Stroke**. Duplicate summons raise **Ink Imprints (`I0`–`I6`)** for massive Specialty, DPS, Skill, and Ultimate scaling.
- **Exponential Progression & Global Character Level:** Uncapped Global Character Level (displaying your custom Scribe moniker when set), Universal Gold Base Stats, Account Shrines, Path EXP, and Artifacts all scale smoothly from Floor 1 into deep endgame floors.
- **Class-Locked 5-Piece Equipment:** Independent 5-slot loadouts per class with class-locked drops, **Equip Best**, **Auto Upgrade**, **Auto Salvage**, per-slot sumi-e piece icons, and separated main-stat / substat card layout.
- **Discipline Socket Matrix:** Unlock 1 Discipline Socket automatically for every mastered Path (up to 16 total). Timed Ultimates display a receding cooldown bar with a live seconds indicator; passive Ultimates render cleanly in their Path's accent color.
- **Background 60s Monolith Grand Trials:** Challenge 4 unlimited infinite-HP DPS Monoliths (*Slate of Ash, Carved Golem, Fluttering Page*, and *Inkwell Vortex* for repeatable Path & Relic pulls) right in-place while main floor combat keeps running in the background. Abandoning early still settles full damage-scaled rewards.
- **Scribe Profile & Save Portability:** Customize your Scribe moniker, vermilion **Hanko Seal Doctrine**, and milestone titles, with full JSON v6 + SHA-256 export/import.
- **Away Boss Progression:** Algebraic resume projection (12h–24h Shrine cap, UTC rollback protection) advances through regular floors and 30s bosses while cached DPS passes the check, then camps before the first unbeatable boss wall to farm until return.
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
