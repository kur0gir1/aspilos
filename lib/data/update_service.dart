import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Parsed metadata for a published ÁSPILOS GitHub Release.
class ReleaseInfo {
  const ReleaseInfo({
    required this.version,
    required this.tag,
    required this.releasePageUrl,
    this.apkFileName,
    this.apkDownloadUrl,
    this.checksumsUrl,
  });

  final String version;
  final String tag;
  final String? apkFileName;
  final String? apkDownloadUrl;
  final String? checksumsUrl;
  final String releasePageUrl;
}

/// Result returned by [UpdateService.checkForUpdates].
class UpdateCheckResult {
  const UpdateCheckResult({
    required this.updateAvailable,
    required this.currentVersion,
    this.latestRelease,
    this.errorMessage,
    this.fromCache = false,
  });

  final bool updateAvailable;
  final String currentVersion;
  final ReleaseInfo? latestRelease;
  final String? errorMessage;
  final bool fromCache;
}

/// Outcome of downloading, verifying, and handing off a GitHub Release APK.
enum ApkInstallStatus {
  launchedInstaller,
  permissionRequired,
  unsupportedPlatform,
  failed,
}

/// Result returned by [UpdateService.downloadAndInstallApk].
class ApkUpdateResult {
  const ApkUpdateResult({
    required this.status,
    required this.message,
    this.filePath,
  });

  final ApkInstallStatus status;
  final String message;
  final String? filePath;
}

/// Optional read-only HTTPS update checker & in-app APK updater against public
/// GitHub Releases (`docs/SECURITY.md §3.2`, `docs/RELEASE.md §1`).
class UpdateService {
  UpdateService({
    http.Client? client,
    Future<String> Function()? currentVersionReader,
    DateTime Function()? clock,
    Future<Directory> Function()? cacheDirectoryProvider,
    Future<ApkInstallStatus> Function(String apkFilePath)? apkInstaller,
    this.cacheTtl = defaultCacheTtl,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null,
       _currentVersionReader = currentVersionReader ?? _defaultVersionReader,
       _clock = clock ?? DateTime.now,
       _cacheDirectoryProvider =
           cacheDirectoryProvider ?? getTemporaryDirectory,
       _apkInstaller = apkInstaller ?? _defaultAndroidApkInstaller;

  static const String latestReleaseEndpoint =
      'https://api.github.com/repos/kur0gir1/aspilos/releases/latest';
  static const String latestManifestFallbackEndpoint =
      'https://github.com/kur0gir1/aspilos/releases/latest/download/release-manifest.json';
  static const String _releaseBaseUrl =
      'https://github.com/kur0gir1/aspilos/releases';
  static const String updaterChannelName = 'dev.kurogiri.aspilos/updater';
  static const Duration defaultCacheTtl = Duration(hours: 6);
  static const Duration _requestTimeout = Duration(seconds: 10);
  static const Duration _downloadTimeout = Duration(minutes: 5);
  static const MethodChannel _updaterChannel = MethodChannel(
    updaterChannelName,
  );

  static final RegExp _sha256LinePattern = RegExp(
    r'^([0-9a-fA-F]{64})\s+\*?(.+)$',
  );

  final http.Client _client;
  final bool _ownsClient;
  final Future<String> Function() _currentVersionReader;
  final DateTime Function() _clock;
  final Future<Directory> Function() _cacheDirectoryProvider;
  final Future<ApkInstallStatus> Function(String apkFilePath) _apkInstaller;
  final Duration cacheTtl;

  UpdateCheckResult? _cachedResult;
  DateTime? _cachedAt;

  /// Releases owned HTTP resources when this service was created without an
  /// injected [http.Client].
  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }

  /// Queries GitHub Releases for the latest version, respecting the 6-hour
  /// cache unless [force] is `true`. Never throws on network or parse errors.
  Future<UpdateCheckResult> checkForUpdates({bool force = false}) async {
    final now = _clock();
    if (!force && _cachedResult != null && _cachedAt != null) {
      final elapsed = now.difference(_cachedAt!);
      if (!elapsed.isNegative && elapsed < cacheTtl) {
        return UpdateCheckResult(
          updateAvailable: _cachedResult!.updateAvailable,
          currentVersion: _cachedResult!.currentVersion,
          latestRelease: _cachedResult!.latestRelease,
          errorMessage: _cachedResult!.errorMessage,
          fromCache: true,
        );
      }
    }

    String currentVersion;
    try {
      currentVersion = await _currentVersionReader();
    } catch (_) {
      return const UpdateCheckResult(
        updateAvailable: false,
        currentVersion: '0.0.0',
        errorMessage: 'Unable to read installed app version.',
      );
    }

    try {
      final response = await _client
          .get(
            Uri.parse(latestReleaseEndpoint),
            headers: const <String, String>{
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'aspilos-updater',
            },
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 403 || response.statusCode == 429) {
        final fallback = await _tryManifestFallback(currentVersion);
        if (fallback != null) {
          _cachedResult = fallback;
          _cachedAt = _clock();
          return fallback;
        }
        return UpdateCheckResult(
          updateAvailable: false,
          currentVersion: currentVersion,
          errorMessage:
              'GitHub Releases rate limit reached (HTTP ${response.statusCode}).',
        );
      }

      if (response.statusCode != 200) {
        return UpdateCheckResult(
          updateAvailable: false,
          currentVersion: currentVersion,
          errorMessage: 'Update check failed (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        return UpdateCheckResult(
          updateAvailable: false,
          currentVersion: currentVersion,
          errorMessage: 'Malformed release metadata payload.',
        );
      }

      final rawTag = decoded['tag_name'];
      final releasePageUrl = _httpsUrlOrNull(decoded['html_url']);
      if (rawTag is! String || rawTag.trim().isEmpty) {
        return UpdateCheckResult(
          updateAvailable: false,
          currentVersion: currentVersion,
          errorMessage: 'Release metadata missing tag_name.',
        );
      }
      if (releasePageUrl == null) {
        return UpdateCheckResult(
          updateAvailable: false,
          currentVersion: currentVersion,
          errorMessage: 'Release metadata missing HTTPS html_url.',
        );
      }

      final tag = rawTag.trim();
      final version = _stripVersionPrefix(tag);

      String? apkFileName;
      String? apkDownloadUrl;
      String? checksumsUrl;

      final assets = decoded['assets'];
      if (assets is List<dynamic>) {
        for (final asset in assets) {
          if (asset is! Map<String, dynamic>) continue;
          final rawName = asset['name'];
          final downloadUrl = _httpsUrlOrNull(asset['browser_download_url']);
          if (rawName is! String || downloadUrl == null) continue;
          final name = rawName.trim();
          if (apkFileName == null && name.toLowerCase().endsWith('.apk')) {
            apkFileName = name;
            apkDownloadUrl = downloadUrl;
          } else if (checksumsUrl == null && name == 'SHA256SUMS.txt') {
            checksumsUrl = downloadUrl;
          }
        }
      }

      final release = ReleaseInfo(
        version: version,
        tag: tag,
        apkFileName: apkFileName,
        apkDownloadUrl: apkDownloadUrl,
        checksumsUrl: checksumsUrl,
        releasePageUrl: releasePageUrl,
      );

      final result = UpdateCheckResult(
        updateAvailable: isNewerVersion(currentVersion, tag),
        currentVersion: currentVersion,
        latestRelease: release,
      );

      _cachedResult = result;
      _cachedAt = _clock();
      return result;
    } on TimeoutException {
      return UpdateCheckResult(
        updateAvailable: false,
        currentVersion: currentVersion,
        errorMessage: 'Update check timed out.',
      );
    } on SocketException {
      return UpdateCheckResult(
        updateAvailable: false,
        currentVersion: currentVersion,
        errorMessage: 'Network unavailable while checking for updates.',
      );
    } on http.ClientException {
      return UpdateCheckResult(
        updateAvailable: false,
        currentVersion: currentVersion,
        errorMessage: 'HTTP client error while checking for updates.',
      );
    } on FormatException {
      return UpdateCheckResult(
        updateAvailable: false,
        currentVersion: currentVersion,
        errorMessage: 'Malformed JSON returned by GitHub Releases.',
      );
    } catch (_) {
      return UpdateCheckResult(
        updateAvailable: false,
        currentVersion: currentVersion,
        errorMessage: 'Unexpected error while checking for updates.',
      );
    }
  }

  /// Rate-limit-free fallback reading `release-manifest.json` directly from
  /// GitHub Releases CDN (`releases/latest/download/release-manifest.json`).
  Future<UpdateCheckResult?> _tryManifestFallback(String currentVersion) async {
    try {
      final response = await _client
          .get(
            Uri.parse(latestManifestFallbackEndpoint),
            headers: const <String, String>{
              'Accept': 'application/json',
              'User-Agent': 'aspilos-updater',
            },
          )
          .timeout(_requestTimeout);
      if (response.statusCode != 200) return null;

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;

      final rawTag = decoded['tag'];
      if (rawTag is! String || rawTag.trim().isEmpty) return null;
      final tag = rawTag.trim();
      final rawVersion = decoded['version'];
      final version = rawVersion is String && rawVersion.trim().isNotEmpty
          ? _stripVersionPrefix(rawVersion.trim())
          : _stripVersionPrefix(tag);

      final rawApk = decoded['apk'];
      final apkFileName = rawApk is String && rawApk.trim().isNotEmpty
          ? rawApk.trim()
          : null;
      final apkDownloadUrl = apkFileName != null
          ? '$_releaseBaseUrl/download/$tag/$apkFileName'
          : null;
      final checksumsUrl = '$_releaseBaseUrl/download/$tag/SHA256SUMS.txt';
      final releasePageUrl = '$_releaseBaseUrl/tag/$tag';

      return UpdateCheckResult(
        updateAvailable: isNewerVersion(currentVersion, tag),
        currentVersion: currentVersion,
        latestRelease: ReleaseInfo(
          version: version,
          tag: tag,
          apkFileName: apkFileName,
          apkDownloadUrl: apkDownloadUrl,
          checksumsUrl: checksumsUrl,
          releasePageUrl: releasePageUrl,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  /// Returns `true` if semantic version [candidate] is strictly newer than
  /// [current]. Leading `v`/`V` prefixes and `+build` suffixes are stripped.
  static bool isNewerVersion(String current, String candidate) {
    final cur = _parseSemver(current);
    final cand = _parseSemver(candidate);
    if (cur == null || cand == null) return false;

    for (var i = 0; i < 3; i++) {
      if (cand[i] != cur[i]) {
        return cand[i] > cur[i];
      }
    }
    return false;
  }

  /// Stream-downloads the release APK into the app-private `updates/` cache
  /// directory, downloads `SHA256SUMS.txt` over HTTPS, verifies the SHA-256
  /// digest (deleting the APK immediately on mismatch or error), and hands off
  /// to the Android package installer. Never throws.
  Future<ApkUpdateResult> downloadAndInstallApk(
    ReleaseInfo release, {
    void Function(int receivedBytes, int? totalBytes)? onProgress,
  }) async {
    final rawApkFileName = release.apkFileName?.trim();
    if (rawApkFileName == null || rawApkFileName.isEmpty) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Release is missing an APK asset.',
      );
    }
    if (rawApkFileName != p.basename(rawApkFileName) ||
        rawApkFileName.contains('..')) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Invalid APK filename in release metadata.',
      );
    }

    final rawApkUrl = release.apkDownloadUrl;
    if (rawApkUrl == null || rawApkUrl.trim().isEmpty) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Release is missing an APK download URL.',
      );
    }
    final apkUrl = _httpsUrlOrNull(rawApkUrl);
    if (apkUrl == null) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Refused non-HTTPS APK download URL.',
      );
    }

    final rawChecksumsUrl = release.checksumsUrl;
    if (rawChecksumsUrl == null || rawChecksumsUrl.trim().isEmpty) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Release is missing SHA256SUMS.txt.',
      );
    }
    final checksumsUrl = _httpsUrlOrNull(rawChecksumsUrl);
    if (checksumsUrl == null) {
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Refused non-HTTPS SHA256SUMS.txt URL.',
      );
    }

    File? apkFile;
    IOSink? fileSink;
    try {
      final cacheRoot = await _cacheDirectoryProvider();
      final updatesDir = Directory(p.join(cacheRoot.path, 'updates'));
      if (!await updatesDir.exists()) {
        await updatesDir.create(recursive: true);
      }
      apkFile = File(p.join(updatesDir.path, rawApkFileName));
      if (await apkFile.exists()) {
        await apkFile.delete();
      }

      final request = http.Request('GET', Uri.parse(apkUrl))
        ..headers['User-Agent'] = 'aspilos-updater'
        ..followRedirects = true
        ..maxRedirects = 5;

      final streamedResponse = await _client
          .send(request)
          .timeout(_downloadTimeout);
      if (streamedResponse.statusCode != 200) {
        return ApkUpdateResult(
          status: ApkInstallStatus.failed,
          message: 'APK download failed (HTTP ${streamedResponse.statusCode}).',
        );
      }

      final totalBytes = streamedResponse.contentLength;
      var receivedBytes = 0;
      final digestSink = _SingleDigestSink();
      final hashInput = sha256.startChunkedConversion(digestSink);
      fileSink = apkFile.openWrite();

      await for (final chunk in streamedResponse.stream.timeout(
        _downloadTimeout,
      )) {
        fileSink.add(chunk);
        hashInput.add(chunk);
        receivedBytes += chunk.length;
        onProgress?.call(receivedBytes, totalBytes);
      }
      await fileSink.flush();
      await fileSink.close();
      fileSink = null;
      hashInput.close();

      final actualHash = digestSink.digest?.toString().toLowerCase();
      if (actualHash == null) {
        await _deleteQuietly(apkFile);
        return const ApkUpdateResult(
          status: ApkInstallStatus.failed,
          message: 'Failed to compute APK SHA-256 digest.',
        );
      }

      final sumsResponse = await _client
          .get(
            Uri.parse(checksumsUrl),
            headers: const <String, String>{'User-Agent': 'aspilos-updater'},
          )
          .timeout(_requestTimeout);
      if (sumsResponse.statusCode != 200) {
        await _deleteQuietly(apkFile);
        return ApkUpdateResult(
          status: ApkInstallStatus.failed,
          message:
              'Failed to download SHA256SUMS.txt (HTTP ${sumsResponse.statusCode}).',
        );
      }

      final expectedHash = _extractExpectedSha256(
        apkFileName: rawApkFileName,
        sha256SumsContent: sumsResponse.body,
      );
      if (expectedHash == null || actualHash != expectedHash) {
        await _deleteQuietly(apkFile);
        return const ApkUpdateResult(
          status: ApkInstallStatus.failed,
          message: 'SHA-256 checksum mismatch; downloaded APK was deleted.',
        );
      }

      final installStatus = await _apkInstaller(apkFile.path);
      switch (installStatus) {
        case ApkInstallStatus.launchedInstaller:
          return ApkUpdateResult(
            status: ApkInstallStatus.launchedInstaller,
            filePath: apkFile.path,
            message:
                'APK verified (SHA-256). Follow Android prompt to install.',
          );
        case ApkInstallStatus.permissionRequired:
          return ApkUpdateResult(
            status: ApkInstallStatus.permissionRequired,
            filePath: apkFile.path,
            message: 'Allow "Install unknown apps" in Android Settings, then tap DOWNLOAD & INSTALL again.',
          );
        case ApkInstallStatus.unsupportedPlatform:
          return ApkUpdateResult(
            status: ApkInstallStatus.unsupportedPlatform,
            filePath: apkFile.path,
            message: 'In-app APK installation is only supported on Android.',
          );
        case ApkInstallStatus.failed:
          return const ApkUpdateResult(
            status: ApkInstallStatus.failed,
            message: 'Unable to launch Android package installer.',
          );
      }
    } on TimeoutException {
      await _closeQuietly(fileSink);
      await _deleteQuietly(apkFile);
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'APK download timed out.',
      );
    } on SocketException {
      await _closeQuietly(fileSink);
      await _deleteQuietly(apkFile);
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Network unavailable while downloading APK.',
      );
    } on http.ClientException {
      await _closeQuietly(fileSink);
      await _deleteQuietly(apkFile);
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'HTTP error while downloading APK.',
      );
    } catch (_) {
      await _closeQuietly(fileSink);
      await _deleteQuietly(apkFile);
      return const ApkUpdateResult(
        status: ApkInstallStatus.failed,
        message: 'Unexpected error while downloading or installing APK.',
      );
    }
  }

  /// Verifies [apkBytes] against the exact [apkFileName] entry in standard
  /// `sha256sum` output (`<64-hex>  <filename>` or `<64-hex> *<filename>`).
  static bool verifyApkSha256({
    required List<int> apkBytes,
    required String apkFileName,
    required String sha256SumsContent,
  }) {
    final expectedHash = _extractExpectedSha256(
      apkFileName: apkFileName,
      sha256SumsContent: sha256SumsContent,
    );
    if (expectedHash == null) return false;
    final actualHash = sha256.convert(apkBytes).toString().toLowerCase();
    return actualHash == expectedHash;
  }

  static String? _extractExpectedSha256({
    required String apkFileName,
    required String sha256SumsContent,
  }) {
    if (apkFileName.isEmpty) return null;

    String? expectedHash;
    for (final line in const LineSplitter().convert(sha256SumsContent)) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      final match = _sha256LinePattern.firstMatch(trimmed);
      if (match == null) continue;
      final hash = match.group(1)!.toLowerCase();
      final fileName = match.group(2)!;
      if (fileName == apkFileName) {
        if (expectedHash != null && expectedHash != hash) {
          return null;
        }
        expectedHash = hash;
      }
    }
    return expectedHash;
  }

  static Future<ApkInstallStatus> _defaultAndroidApkInstaller(
    String apkFilePath,
  ) async {
    if (!Platform.isAndroid) {
      return ApkInstallStatus.unsupportedPlatform;
    }
    try {
      final outcome = await _updaterChannel.invokeMethod<String>(
        'installApk',
        <String, Object>{'filePath': apkFilePath},
      );
      switch (outcome) {
        case 'launched':
          return ApkInstallStatus.launchedInstaller;
        case 'permission_required':
          return ApkInstallStatus.permissionRequired;
        default:
          return ApkInstallStatus.failed;
      }
    } on PlatformException {
      return ApkInstallStatus.failed;
    } on MissingPluginException {
      return ApkInstallStatus.failed;
    }
  }

  static Future<void> _closeQuietly(IOSink? sink) async {
    if (sink == null) return;
    try {
      await sink.close();
    } catch (_) {}
  }

  static Future<void> _deleteQuietly(File? file) async {
    if (file == null) return;
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  static Future<String> _defaultVersionReader() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  static String _stripVersionPrefix(String raw) {
    var s = raw.trim();
    if (s.startsWith('v') || s.startsWith('V')) {
      s = s.substring(1);
    }
    return s;
  }

  static List<int>? _parseSemver(String raw) {
    var normalized = _stripVersionPrefix(raw);
    if (normalized.isEmpty) return null;

    final plusIndex = normalized.indexOf('+');
    if (plusIndex != -1) {
      normalized = normalized.substring(0, plusIndex);
    }

    final parts = normalized.split('.');
    if (parts.length < 2 || parts.length > 3) return null;

    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    final patch = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (major == null || minor == null || patch == null) return null;
    if (major < 0 || minor < 0 || patch < 0) return null;

    return <int>[major, minor, patch];
  }

  static String? _httpsUrlOrNull(Object? raw) {
    if (raw is! String) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty) {
      return null;
    }
    return trimmed;
  }
}

class _SingleDigestSink implements Sink<Digest> {
  Digest? digest;

  @override
  void add(Digest data) {
    digest = data;
  }

  @override
  void close() {}
}
