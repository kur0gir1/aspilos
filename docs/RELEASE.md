# RELEASE RUNBOOK: ÁSPILOS

## 1. Distribution Model (v2.5.0 — Hybrid Option C: Shorebird OTA + In-App GitHub Release APK)

ÁSPILOS uses a two-track in-app update pipeline so players do not need to manually reinstall APKs for routine updates:
- **Track 1 — Shorebird OTA Code Push (Routine Dart / UI / Balance Updates):**
  - `shorebird_code_push` checks for signed Dart patches on startup and in Settings, downloads them silently/in-app, and applies on the next restart without prompting for APK installation.
  - Only works when the native Android/iOS binary (`pubspec.yaml` native plugins, Flutter engine, `AndroidManifest.xml`) matches the published Shorebird release.
- **Track 2 — In-App GitHub Release APK Self-Updater (Native / Engine Upgrades):**
  - Pushing a version tag (`v2.5.0`, etc.) triggers `.github/workflows/release.yml`, which runs all tests, builds the signed release APK (`ASPILOS_DEV=false`), generates `SHA256SUMS.txt` and `release-manifest.json`, and publishes a public GitHub Release (`kur0gir1/aspilos`).
  - Inside the app (Settings → **Check for Updates**, plus a non-blocking startup check throttled to once per 6 hours), `UpdateService` queries `https://api.github.com/repos/kur0gir1/aspilos/releases/latest`, compares semver, stream-downloads the release `.apk` + `SHA256SUMS.txt` with a progress indicator, verifies exact SHA-256 (aborting and deleting on mismatch), and triggers Android's in-place update prompt via `FileProvider` + `REQUEST_INSTALL_PACKAGES` (no browser or file manager required).

## 2. Versioning Policy

Semantic Versioning in `pubspec.yaml` (`MAJOR.MINOR.PATCH+BUILD_NUMBER`) matching Git tags (`vMAJOR.MINOR.PATCH`):
- `MAJOR`: Breaking save schema or major gameplay overhaul.
- `MINOR`: New Paths, Ultimates, or user-facing features (backward-compatible Drift migrations).
- `PATCH`: Balance tuning, bug fixes, performance/a11y fixes.
- `BUILD_NUMBER`: Strictly monotonically increasing integer.

## 3. App Identifiers & Signing (Owner-Only — Never Commit Keys)

| Platform | Field | Value |
| :--- | :--- | :--- |
| **Android** | `applicationId` | `dev.kurogiri.aspilos` *(confirm/adjust before first signed release)* |
| **Android** | `minSdk` / `targetSdk` | `26` (Android 8.0) / Latest stable Android SDK |
| **iOS (Future)** | `PRODUCT_BUNDLE_IDENTIFIER` | `dev.kurogiri.aspilos` *(requires Apple Developer account for sideload/TestFlight)* |

### Owner-Only Signing & Shorebird Setup (GitHub Actions Secrets)
Never commit `.jks`, `.keystore`, or `key.properties` to the public repo. Configure these repository secrets in **GitHub → Settings → Secrets and variables → Actions**:
1. `ANDROID_KEYSTORE_BASE64`: Base64-encoded release `.jks` file (`base64 -w 0 upload-keystore.jks`).
2. `ANDROID_KEYSTORE_PASSWORD`: Keystore password.
3. `ANDROID_KEY_ALIAS`: Signing key alias.
4. `ANDROID_KEY_PASSWORD`: Signing key password.
5. `SHOREBIRD_TOKEN`: CI auth token (`shorebird login:ci`) for publishing Shorebird OTA releases/patches.

*(One-time local owner setup: run `shorebird init` to generate `shorebird.yaml`, and cut the baseline binary with `shorebird release android` before issuing `shorebird patch android` OTA updates. If Android signing secrets are not yet configured, `release.yml` fails fast on tagged releases so unsigned/debug-signed binaries are never accidentally published.)*

## 4. Reproducible Release Commands

```bash
# 1. Verify clean tree & full test suite locally
git status --short
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
flutter test

# 2. Local release APK build (uses local gitignored android/key.properties)
flutter build apk --release --obfuscate --split-debug-info=build/symbols/android

# 3. Publish full native GitHub Release (native/plugin/engine changes)
git tag v2.5.0
git push origin v2.5.0

# 4. Publish Shorebird OTA patch (Dart/UI/game-logic updates without APK reinstall)
shorebird patch android --release-version=2.5.0+3
```

## 5. Pre-Release Checklist

- [ ] `specs.md`, `docs/PALETTE.md`, and `docs/` reflect the exact shipped formulas, socket floors (`100/200/300/400/500`), Drift `schemaVersion: 3`, and v2.5.0 specs.
- [ ] `pubspec.yaml` version and build number match the Git tag (`vMAJOR.MINOR.PATCH`).
- [ ] `.github/workflows/ci.yml` (`secret-scan` + `flutter-checks`) is green on `main`.
- [ ] `ASPILOS_DEV` is `false` (verified no Dev/QA menu in release binary).
- [ ] Zero secrets or keystores tracked in git (`git ls-files` check passes).
- [ ] Manual device checks from `docs/TESTING.md §3` completed (60 fps profile, TalkBack/VoiceOver, haptics, cold-kill persistence, `v2 → v3` save migration & JSON export/import, Shorebird OTA patch restart, and in-app GitHub APK download + SHA-256 + `FileProvider` install prompt).
- [ ] Photosensitivity check: Rogue + Cook combat verified at $\le 2\text{ Hz}$ enemy-only yellow crit flash + class crit VFX (no full-box strobe), and `Reduce Flash` / OS `Reduce Motion` suppresses flashes and jitter.
