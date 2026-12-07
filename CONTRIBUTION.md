# Contributing to ÁSPILOS

Thanks for your interest in contributing to **ÁSPILOS**. This guide covers local setup, coding standards, and the pull request workflow.

## Prerequisites
- **Flutter SDK** (stable channel with Dart 3.x)
- **Git**
- An Android/iOS emulator or physical device (optional for unit/widget tests)

## Getting Started
1. Fork the repository and clone your fork:
   ```bash
   git clone https://github.com/<your-username>/aspilos.git
   cd aspilos
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the app locally:
   ```bash
   flutter run
   ```

## Development Workflow
1. Create a focused branch from `main`:
   ```bash
   git checkout -b feat/your-feature-name
   ```
2. Keep changes scoped and preserve backward compatibility for existing saves (Drift migrations and JSON save portability).
3. If you modify Drift database tables in `lib/data/tables.dart`, regenerate code with:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Add or update unit/widget tests under `test/` for any new logic or bug fixes.

## Pre-Commit Quality Gate
Before opening a pull request, run all three checks locally and confirm they pass:

```bash
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
flutter test
```

## Guidelines
- **Accessibility:** Follow [docs/ACCESSIBILITY.md](docs/ACCESSIBILITY.md) (minimum tap targets, semantic labels, color contrast, and reduced-motion/flash guards).
- **Design System:** Use the theme tokens in `AspilosColors` and [docs/PALETTE.md](docs/PALETTE.md) rather than hardcoded colors.
- **Security:** Never commit keystores (`.jks`, `.keystore`), `key.properties`, API tokens, or credentials. See [docs/SECURITY.md](docs/SECURITY.md).
- **Commit Messages:** Use clear, conventional-style messages (e.g., `feat(...)`, `fix(...)`, `docs(...)`, `refactor(...)`).

## Opening a Pull Request
- Target the `main` branch.
- Describe *what* changed and *why*, and note any tests or manual checks performed.
- Ensure CI checks pass before requesting review.
