# RELEASE RUNBOOK: ÁSPILOS

## 1. Distribution Model (v1 — In-App via Public GitHub Releases)

For v1, ÁSPILOS is distributed directly from **public GitHub Releases** (`kur0gir1/aspilos`) with an **in-app update checker**:
- Pushing a version tag (`v1.0.0`, `v1.1.0`, etc.) triggers `.github/workflows/release.yml`.
- GitHub Actions runs all tests, builds the release APK (`ASPILOS_DEV=false`), generates `SHA256SUMS.txt` and `release-manifest.json`, and publishes a public GitHub Release.
- Inside the app (Settings → **Check for Updates**, plus a non-blocking startup check throttled to once per 6 hours), ÁSPILOS fetches `https://api.github.com/repos/kur0gir1/aspilos/releases/latest`, compares semver, verifies the downloaded APK's SHA-256 against `SHA256SUMS.txt`, and prompts the user to install.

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

### Owner-Only Signing Setup (GitHub Actions Secrets)
Never commit `.jks`, `.keystore`, or `key.properties` to the public repo. Configure these repository secrets in **GitHub → Settings → Secrets and variables → Actions**:
1. `ANDROID_KEYSTORE_BASE64`: Base64-encoded release `.jks` file (`base64 -w 0 upload-keystore.jks`).
2. `ANDROID_KEYSTORE_PASSWORD`: Keystore password.
3. `ANDROID_KEY_ALIAS`: Signing key alias.
4. `ANDROID_KEY_PASSWORD`: Signing key password.

*(If signing secrets are not yet configured, `release.yml` fails fast on tagged releases so unsigned/debug-signed binaries are never accidentally published as production releases.)*

## 4. Reproducible Release Commands

```bash
# 1. Verify clean tree & full test suite locally
git status --short
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
flutter test

# 2. Local release APK build (uses local gitignored android/key.properties)
flutter build apk --release --obfuscate --split-debug-info=build/symbols/android

# 3. Publish automated GitHub Release
git tag v1.0.0
git push origin v1.0.0
```

## 5. Pre-Release Checklist

- [ ] `specs.md`, `docs/PALETTE.md`, and `docs/` reflect the exact shipped formulas, socket floors (`100/200/300/400/500`), and schema version.
- [ ] `pubspec.yaml` version and build number match the Git tag (`vMAJOR.MINOR.PATCH`).
- [ ] `.github/workflows/ci.yml` (`secret-scan` + `flutter-checks`) is green on `main`.
- [ ] `ASPILOS_DEV` is `false` (verified no Dev/QA menu in release binary).
- [ ] Zero secrets or keystores tracked in git (`git ls-files` check passes).
- [ ] Manual device checks from `docs/TESTING.md §3` completed (60 fps profile, TalkBack/VoiceOver, haptics, cold-kill persistence, JSON export/import, in-app GitHub Release update check & SHA-256 verification).
- [ ] Photosensitivity check: Rogue + Cook combat verified at $\le 2\text{ Hz}$ crit flash, and `Reduce Flash` / OS `Reduce Motion` suppresses flashes and jitter.
