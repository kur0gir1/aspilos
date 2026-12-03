# SECURITY & SAVE INTEGRITY: ÁSPILOS

## 1. Controls at a Glance

| Control | Mechanism | Scope |
| :--- | :--- | :--- |
| **Network Surface** | Zero gameplay/telemetry network calls; strictly optional HTTPS `GET` to public GitHub Releases API (`https://api.github.com/repos/kur0gir1/aspilos/releases/latest` + release assets) and Shorebird OTA patch CDN (`shorebird_code_push`) for signed in-app updates | `UpdateService` & Shorebird only |
| **Update Integrity** | Shorebird OTA delivers signed Dart patches; native GitHub Release APKs are SHA-256 verified against `SHA256SUMS.txt` (deleted immediately on mismatch) before launching Android's `FileProvider` + `REQUEST_INSTALL_PACKAGES` installer | `UpdateService` |
| **Public Repo Secret Hygiene** | `.gitignore` blocks keystores/secrets (`*.jks`, `*.keystore`, `key.properties`, `*.p12`, `.env*`) + automated CI secret/forbidden-file scan on every push & PR | `.github/workflows/ci.yml` |
| **SQLite Injection Defense** | Compile-time parameterized Drift queries only (no raw string interpolation) | `lib/data/` |
| **Save Export Integrity** | SHA-256 checksum (`checksumSha256`) over canonicalized UTF-8 JSON payload | `SavePortabilityService` |
| **Import Validation** | Size cap (`<= 256 KB`), `schemaVersion` check (`1`, `2`, `3`), enum allowlists, finite `BigNum` bounds, class-locked artifact invariants, atomic Drift transaction | `SavePortabilityService` |
| **Clock Tamper Defense** | UTC delta clamping (`Δt < 0 → 0`, max `43,200s`–`86,400s` via Shrine), zero negative deductions | `OfflineProjectionService` |
| **Dev Tool Stripping** | Compile-time `const bool.fromEnvironment('ASPILOS_DEV')` tree-shaken out of release builds | `lib/dev/` |

## 2. Threat Model (Public Repo, Offline-First Single-Player RPG)

ÁSPILOS is a **public open-source repository** with **no user accounts, no cloud backend, no payments/IAP, and no multiplayer leaderboards**. The security boundary focuses on:
- **In Scope:**
  - Preventing signing keys, Shorebird tokens, API tokens, or credentials from ever entering the public Git history.
  - Verifying in-app update downloads (signed Shorebird OTA patches + HTTPS GitHub Release APKs matched against `SHA256SUMS.txt` before `FileProvider` handoff).
  - Rejecting corrupted, truncated, or maliciously crafted JSON save imports (`NaN`, illegal states, duplicate Ultimates, off-class equipped artifacts).
  - Handling device clock rollbacks without corrupting offline progression.
  - Stripping Dev/QA cheat menus from release binaries.
- **Out of Scope:**
  - Preventing a rooted/jailbroken device owner from editing their own local SQLite database.

## 3. Resource-by-Resource Rules

### 3.1 Public Repository & CI Secrets
- **Never commit:** `*.jks`, `*.keystore`, `android/key.properties`, `*.p12`, `*.mobileprovision`, `*.pem`, `.env`, `.env.*`, or service-account JSON files.
- **Signing keys & Shorebird CI auth live exclusively in GitHub Actions Secrets** (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `SHOREBIRD_TOKEN`) and are decoded only into ephemeral runner temp files during `release.yml`.
- Every PR and push runs `.github/workflows/ci.yml` (`secret-scan` job) to block forbidden files and leaked tokens.

### 3.2 In-App Hybrid Updater (Option C: Shorebird OTA + GitHub Release APK)
- **Track 1 (Shorebird OTA):** Uses `shorebird_code_push` over HTTPS to download signed Dart patches for the running release binary, applying them on next app restart with zero third-party analytics.
- **Track 2 (GitHub Releases APK):** Queries only the hardcoded HTTPS endpoint `https://api.github.com/repos/kur0gir1/aspilos/releases/latest` (no auth token required for public repos; never embed a GitHub PAT in the app binary). Compares semantic version tags (`vMAJOR.MINOR.PATCH`) against `package_info_plus` version.
- Streams `aspilos-v<version>-release.apk` into app-private cache (`getTemporaryDirectory()` / `getApplicationSupportDirectory()`) with progress reporting, downloads `SHA256SUMS.txt` over HTTPS only, verifies exact SHA-256 match (deleting the cached APK immediately if verification fails), and hands off strictly via Android `FileProvider` + `REQUEST_INSTALL_PACKAGES` (never broad external storage). Fails gracefully when offline.

### 3.3 Local Drift SQLite Database (`aspilos.sqlite`)
- Stored in the app's private sandbox (`getApplicationDocumentsDirectory()`).
- Parameterized Drift APIs only; all multi-table writes run inside `db.transaction(() async { ... })`.

### 3.4 JSON Save Export / Import (`schemaVersion: 3`, Backward-Compatible `v1`/`v2` Import)
Every import MUST pass all checks before opening a write transaction:
1. **Byte size:** `utf8.encode(raw).length <= 262144` (256 KB).
2. **Envelope:** Valid JSON object with `schemaVersion` in `{1, 2, 3}`, `checksumSha256` (64-char hex), and `payload` object.
3. **Checksum:** `sha256(canonicalJson(payload)) == checksumSha256`.
4. **Domain Allowlists & Bounds:**
   - `activePathId` and every `pathId` in `{'warrior','mage','rogue','scribe','cook','blacksmith'}`.
   - Every `materialId` in `{'iron_shavings','lampblack_soot','graphite_dust','oak_gall_ink','coarse_salt','coal_cinders'}`.
   - `specialtyBuyMode` (when present) in `{'x1','x10','max'}`; `autoUpgradeArtifacts` is boolean.
   - `currentFloor >= 1`, `highestFloor >= currentFloor`, `floorKills` in `0..9`.
   - `currentLevel` in `1..100`, `statLevel >= 0`.
   - `socketIndex` in `0..4`; no duplicate non-null `equippedPathUltimate`; equipped Ultimate's Path must have `isMastered == true` and socket must be unlocked for `highestFloor` (`100/200/300/400/500`).
   - Every `ArtifactItem` has valid `setPathId`, `slotId`, `rarityId`, `enhanceLevel` in `0..20`, finite non-negative stat rolls, and no duplicate `(setPathId, equippedSlotId)` equipped entries (each class loadout is strictly class-locked and unique per slot).
   - Every `BigNum` pair has finite `mantissa >= 0.0` and `exponent` within `[-1000000, 1000000]`.
5. **User Confirmation:** UI requires an explicit destructive confirmation dialog (`Vermilion Seal` CTA) before overwriting the local database.

## 4. Local Audit / Anomaly Log

No remote logging. In-memory ring buffer (last 50 events, viewable in Dev Mode) records clock rollbacks, `BigNum` clamp recoveries, failed JSON import reason codes, and update checksum mismatches.

## 5. Residual Risks

- **Shared-device save overwrite:** Physical device access allows local save overwrite. Accepted for offline single-player v1.
- **Forward clock-skip:** Moving the clock forward up to 12h grants offline progress (rollback protection activates when reverted).
- **GitHub Releases API rate limit:** Unauthenticated GitHub API allows 60 req/hr per IP; app caches update checks for 6 hours and falls back silently on `403`/`429`.

## 6. Verification Commands

```bash
# Run security & save-import validation tests
flutter test test/data/save_portability_test.dart test/domain/offline_projection_test.dart

# Verify zero forbidden secret files are tracked in git
git ls-files | grep -iE '\.(jks|keystore|p12|mobileprovision|pem)$|key\.properties|\.env' && exit 1 || echo "OK: no secret files tracked"
```

## 7. Concrete Follow-Ups (Post-v1)

- If migrating to Google Play / App Store or adding cloud sync in v2, add store-managed updates and server-authoritative sync rules.
