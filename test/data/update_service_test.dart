import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aspilos/data/ota_update_service.dart';
import 'package:aspilos/data/update_service.dart';
import 'package:aspilos/domain/bignum.dart';
import 'package:aspilos/domain/offline_projection.dart';
import 'package:aspilos/domain/path_id.dart';
import 'package:aspilos/theme/aspilos_theme.dart';
import 'package:aspilos/ui/widgets/offline_summary_dialog.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('UpdateService.isNewerVersion', () {
    test('compares major, minor, patch and strips v prefix / build suffix', () {
      expect(UpdateService.isNewerVersion('1.0.0', 'v1.0.1'), isTrue);
      expect(UpdateService.isNewerVersion('1.0.0', 'v1.1.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.0.0', 'v2.0.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.9.9', 'v1.10.0'), isTrue);
      expect(UpdateService.isNewerVersion('1.0.0', 'v1.0.0'), isFalse);
      expect(UpdateService.isNewerVersion('1.0.0', 'v0.9.9'), isFalse);
      expect(UpdateService.isNewerVersion('1.0.0+5', 'v1.0.0'), isFalse);
      expect(UpdateService.isNewerVersion('1.0.0+5', 'v1.0.1+2'), isTrue);
      expect(UpdateService.isNewerVersion('1.0.0', 'invalid'), isFalse);
    });
  });

  group('UpdateService.checkForUpdates', () {
    String releaseJson({
      String tagName = 'v1.2.0',
      String htmlUrl =
          'https://github.com/kur0gir1/aspilos/releases/tag/v1.2.0',
      String apkUrl = 'https://github.com/kur0gir1/aspilos/releases/download/v1.2.0/aspilos-v1.2.0-release.apk',
      String checksumsUrl = 'https://github.com/kur0gir1/aspilos/releases/download/v1.2.0/SHA256SUMS.txt',
    }) {
      return jsonEncode(<String, Object?>{
        'tag_name': tagName,
        'html_url': htmlUrl,
        'assets': <Map<String, Object?>>[
          <String, Object?>{
            'name': 'aspilos-v1.2.0-release.apk',
            'browser_download_url': apkUrl,
          },
          <String, Object?>{
            'name': 'SHA256SUMS.txt',
            'browser_download_url': checksumsUrl,
          },
        ],
      });
    }

    test('parses latest GitHub Release JSON and enforces headers', () async {
      late http.Request capturedRequest;
      final client = MockClient((request) async {
        capturedRequest = request;
        return http.Response(releaseJson(), 200);
      });

      final service = UpdateService(
        client: client,
        currentVersionReader: () async => '1.0.0+1',
      );

      final result = await service.checkForUpdates();

      expect(
        capturedRequest.url.toString(),
        UpdateService.latestReleaseEndpoint,
      );
      expect(capturedRequest.headers['Accept'], 'application/vnd.github+json');
      expect(capturedRequest.headers['User-Agent'], 'aspilos-updater');

      expect(result.errorMessage, isNull);
      expect(result.fromCache, isFalse);
      expect(result.currentVersion, '1.0.0+1');
      expect(result.updateAvailable, isTrue);
      expect(result.latestRelease, isNotNull);
      expect(result.latestRelease!.tag, 'v1.2.0');
      expect(result.latestRelease!.version, '1.2.0');
      expect(result.latestRelease!.apkFileName, 'aspilos-v1.2.0-release.apk');
      expect(
        result.latestRelease!.apkDownloadUrl,
        'https://github.com/kur0gir1/aspilos/releases/download/v1.2.0/aspilos-v1.2.0-release.apk',
      );
      expect(
        result.latestRelease!.checksumsUrl,
        'https://github.com/kur0gir1/aspilos/releases/download/v1.2.0/SHA256SUMS.txt',
      );
      expect(
        result.latestRelease!.releasePageUrl,
        'https://github.com/kur0gir1/aspilos/releases/tag/v1.2.0',
      );
    });

    test(
      'caches responses for 6 hours and bypasses when force is true',
      () async {
        var httpCalls = 0;
        var now = DateTime.utc(2026, 6, 1, 12, 0, 0);

        final client = MockClient((request) async {
          httpCalls++;
          final tag = httpCalls == 1 ? 'v1.1.0' : 'v1.2.0';
          return http.Response(releaseJson(tagName: tag), 200);
        });

        final service = UpdateService(
          client: client,
          currentVersionReader: () async => '1.0.0',
          clock: () => now,
        );

        final first = await service.checkForUpdates();
        expect(httpCalls, 1);
        expect(first.fromCache, isFalse);
        expect(first.latestRelease?.tag, 'v1.1.0');

        now = now.add(const Duration(hours: 5, minutes: 59));
        final second = await service.checkForUpdates();
        expect(httpCalls, 1);
        expect(second.fromCache, isTrue);
        expect(second.latestRelease?.tag, 'v1.1.0');

        final forced = await service.checkForUpdates(force: true);
        expect(httpCalls, 2);
        expect(forced.fromCache, isFalse);
        expect(forced.latestRelease?.tag, 'v1.2.0');

        now = now.add(const Duration(hours: 6, minutes: 1));
        final afterExpiry = await service.checkForUpdates();
        expect(httpCalls, 3);
        expect(afterExpiry.fromCache, isFalse);
      },
    );

    test('falls back to CDN release-manifest.json when GitHub API returns 403 rate limit', () async {
      final client = MockClient((request) async {
        if (request.url.toString() == UpdateService.latestReleaseEndpoint) {
          return http.Response('rate limit exceeded', 403);
        }
        if (request.url.toString() ==
            UpdateService.latestManifestFallbackEndpoint) {
          return http.Response(
            jsonEncode(<String, Object?>{
              'version': '4.0.0',
              'tag': 'v4.0.0',
              'apk': 'aspilos-v4.0.0-release.apk',
              'sha256': 'a' * 64,
            }),
            200,
          );
        }
        return http.Response('not found', 404);
      });

      final service = UpdateService(
        client: client,
        currentVersionReader: () async => '3.7.0+10',
      );

      final result = await service.checkForUpdates();
      expect(result.errorMessage, isNull);
      expect(result.updateAvailable, isTrue);
      expect(result.latestRelease?.tag, 'v4.0.0');
      expect(result.latestRelease?.version, '4.0.0');
      expect(
        result.latestRelease?.apkDownloadUrl,
        'https://github.com/kur0gir1/aspilos/releases/download/v4.0.0/aspilos-v4.0.0-release.apk',
      );
      expect(
        result.latestRelease?.checksumsUrl,
        'https://github.com/kur0gir1/aspilos/releases/download/v4.0.0/SHA256SUMS.txt',
      );
    });

    test('handles HTTP 403 rate limit gracefully without throwing', () async {
      final client = MockClient((request) async {
        return http.Response('{"message":"API rate limit exceeded"}', 403);
      });

      final service = UpdateService(
        client: client,
        currentVersionReader: () async => '1.0.0',
      );

      final result = await service.checkForUpdates();

      expect(result.updateAvailable, isFalse);
      expect(result.latestRelease, isNull);
      expect(result.fromCache, isFalse);
      expect(result.errorMessage, contains('403'));
    });

    test(
      'handles SocketException, TimeoutException, and bad JSON gracefully',
      () async {
        final socketService = UpdateService(
          client: MockClient(
            (_) async => throw const SocketException('offline'),
          ),
          currentVersionReader: () async => '1.0.0',
        );
        final socketResult = await socketService.checkForUpdates();
        expect(socketResult.updateAvailable, isFalse);
        expect(socketResult.errorMessage, isNotNull);

        final timeoutService = UpdateService(
          client: MockClient((_) async => throw TimeoutException('timed out')),
          currentVersionReader: () async => '1.0.0',
        );
        final timeoutResult = await timeoutService.checkForUpdates();
        expect(timeoutResult.updateAvailable, isFalse);
        expect(timeoutResult.errorMessage, isNotNull);

        final badJsonService = UpdateService(
          client: MockClient((_) async => http.Response('not-json', 200)),
          currentVersionReader: () async => '1.0.0',
        );
        final badJsonResult = await badJsonService.checkForUpdates();
        expect(badJsonResult.updateAvailable, isFalse);
        expect(badJsonResult.errorMessage, isNotNull);
      },
    );

    test('ignores non-HTTPS asset URLs', () async {
      final client = MockClient((_) async {
        return http.Response(
          releaseJson(
            apkUrl: 'http://insecure.example.com/aspilos-v1.2.0-release.apk',
            checksumsUrl: 'http://insecure.example.com/SHA256SUMS.txt',
          ),
          200,
        );
      });

      final service = UpdateService(
        client: client,
        currentVersionReader: () async => '1.0.0',
      );

      final result = await service.checkForUpdates();
      expect(result.latestRelease, isNotNull);
      expect(result.latestRelease!.apkDownloadUrl, isNull);
      expect(result.latestRelease!.checksumsUrl, isNull);
    });
  });

  group('UpdateService.verifyApkSha256', () {
    final apkBytes = utf8.encode('aspilos-release-apk-binary-payload');
    final validHash = sha256.convert(apkBytes).toString();
    const fileName = 'aspilos-v1.2.0-release.apk';

    test('matches standard two-space and binary asterisk sha256sum lines', () {
      final twoSpaceSums = '$validHash  $fileName\n';
      expect(
        UpdateService.verifyApkSha256(
          apkBytes: apkBytes,
          apkFileName: fileName,
          sha256SumsContent: twoSpaceSums,
        ),
        isTrue,
      );

      final upperBinarySums =
          '0000000000000000000000000000000000000000000000000000000000000000  other.txt\r\n'
          '${validHash.toUpperCase()} *$fileName\r\n';
      expect(
        UpdateService.verifyApkSha256(
          apkBytes: apkBytes,
          apkFileName: fileName,
          sha256SumsContent: upperBinarySums,
        ),
        isTrue,
      );
    });

    test('rejects checksum mismatch and missing filename', () {
      final mismatchSums = '${'a' * 64}  $fileName\n';
      expect(
        UpdateService.verifyApkSha256(
          apkBytes: apkBytes,
          apkFileName: fileName,
          sha256SumsContent: mismatchSums,
        ),
        isFalse,
      );

      final missingFileSums = '$validHash  other-release.apk\n';
      expect(
        UpdateService.verifyApkSha256(
          apkBytes: apkBytes,
          apkFileName: fileName,
          sha256SumsContent: missingFileSums,
        ),
        isFalse,
      );
    });
  });

  group('UpdateService.downloadAndInstallApk', () {
    const apkFileName = 'aspilos-v2.5.0-release.apk';
    const apkUrl =
        'https://github.com/kur0gir1/aspilos/releases/download/v2.5.0/$apkFileName';
    const sumsUrl =
        'https://github.com/kur0gir1/aspilos/releases/download/v2.5.0/SHA256SUMS.txt';

    ReleaseInfo makeRelease({
      String? downloadUrl = apkUrl,
      String? fileName = apkFileName,
      String? checksumsUrl = sumsUrl,
    }) {
      return ReleaseInfo(
        version: '2.5.0',
        tag: 'v2.5.0',
        releasePageUrl:
            'https://github.com/kur0gir1/aspilos/releases/tag/v2.5.0',
        apkFileName: fileName,
        apkDownloadUrl: downloadUrl,
        checksumsUrl: checksumsUrl,
      );
    }

    test('streams APK with progress events, verifies SHA-256, and hands off to installer', () async {
      final chunk1 = utf8.encode('aspilos-apk-chunk-1-');
      final chunk2 = utf8.encode('aspilos-apk-chunk-2');
      final fullBytes = <int>[...chunk1, ...chunk2];
      final validHash = sha256.convert(fullBytes).toString();
      final tempDir = await Directory.systemTemp.createTemp('aspilos_upd_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final client = MockClient.streaming((request, bodyStream) async {
        if (request.url.toString() == apkUrl) {
          return http.StreamedResponse(
            Stream<List<int>>.fromIterable(<List<int>>[chunk1, chunk2]),
            200,
            contentLength: fullBytes.length,
          );
        }
        if (request.url.toString() == sumsUrl) {
          final sumsBytes = utf8.encode('$validHash  $apkFileName\n');
          return http.StreamedResponse(
            Stream<List<int>>.value(sumsBytes),
            200,
            contentLength: sumsBytes.length,
          );
        }
        return http.StreamedResponse(const Stream<List<int>>.empty(), 404);
      });

      String? installedPath;
      final service = UpdateService(
        client: client,
        cacheDirectoryProvider: () async => tempDir,
        apkInstaller: (path) async {
          installedPath = path;
          return ApkInstallStatus.launchedInstaller;
        },
      );

      final progressEvents = <(int, int?)>[];
      final result = await service.downloadAndInstallApk(
        makeRelease(),
        onProgress: (received, total) => progressEvents.add((received, total)),
      );

      expect(result.status, ApkInstallStatus.launchedInstaller);
      expect(result.filePath, isNotNull);
      expect(installedPath, result.filePath);
      expect(File(result.filePath!).existsSync(), isTrue);
      expect(File(result.filePath!).readAsBytesSync(), fullBytes);
      expect(progressEvents, <(int, int?)>[
        (chunk1.length, fullBytes.length),
        (fullBytes.length, fullBytes.length),
      ]);
    });

    test('deletes downloaded APK immediately on SHA-256 mismatch', () async {
      final payload = utf8.encode('tampered-apk-bytes');
      final tempDir = await Directory.systemTemp.createTemp('aspilos_bad_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final client = MockClient.streaming((request, bodyStream) async {
        if (request.url.toString() == apkUrl) {
          return http.StreamedResponse(
            Stream<List<int>>.value(payload),
            200,
            contentLength: payload.length,
          );
        }
        if (request.url.toString() == sumsUrl) {
          final badSums = utf8.encode('${'f' * 64}  $apkFileName\n');
          return http.StreamedResponse(
            Stream<List<int>>.value(badSums),
            200,
            contentLength: badSums.length,
          );
        }
        return http.StreamedResponse(const Stream<List<int>>.empty(), 404);
      });

      var installerCalled = false;
      final service = UpdateService(
        client: client,
        cacheDirectoryProvider: () async => tempDir,
        apkInstaller: (_) async {
          installerCalled = true;
          return ApkInstallStatus.launchedInstaller;
        },
      );

      final result = await service.downloadAndInstallApk(makeRelease());

      expect(result.status, ApkInstallStatus.failed);
      expect(result.filePath, isNull);
      expect(result.message, contains('SHA-256'));
      expect(installerCalled, isFalse);

      final expectedFile = File(
        '${tempDir.path}${Platform.pathSeparator}updates${Platform.pathSeparator}$apkFileName',
      );
      expect(expectedFile.existsSync(), isFalse);
    });

    test(
      'rejects non-HTTPS APK or checksum URLs without hitting network',
      () async {
        var httpCalled = false;
        final service = UpdateService(
          client: MockClient((_) async {
            httpCalled = true;
            return http.Response('', 200);
          }),
        );

        final insecureApk = await service.downloadAndInstallApk(
          makeRelease(downloadUrl: 'http://insecure.example.com/$apkFileName'),
        );
        expect(insecureApk.status, ApkInstallStatus.failed);
        expect(insecureApk.message, contains('non-HTTPS'));

        final insecureSums = await service.downloadAndInstallApk(
          makeRelease(
            checksumsUrl: 'http://insecure.example.com/SHA256SUMS.txt',
          ),
        );
        expect(insecureSums.status, ApkInstallStatus.failed);
        expect(insecureSums.message, contains('non-HTTPS'));
        expect(httpCalled, isFalse);
      },
    );

    test('handles missing APK or SHA256SUMS.txt asset cleanly', () async {
      final service = UpdateService(
        client: MockClient((_) async => http.Response('', 200)),
      );

      final missingApk = await service.downloadAndInstallApk(
        makeRelease(downloadUrl: null, fileName: null),
      );
      expect(missingApk.status, ApkInstallStatus.failed);
      expect(missingApk.message, contains('APK'));

      final missingSums = await service.downloadAndInstallApk(
        makeRelease(checksumsUrl: null),
      );
      expect(missingSums.status, ApkInstallStatus.failed);
      expect(missingSums.message, contains('SHA256SUMS.txt'));
    });
  });

  group('OtaUpdateService', () {
    test(
      'reports unavailable cleanly in unit tests without throwing',
      () async {
        final service = OtaUpdateService();
        expect(service.isAvailable, isFalse);
        expect(await service.readCurrentPatchNumber(), isNull);

        final result = await service.checkAndDownloadPatch();
        expect(result.status, OtaUpdateStatus.unavailable);
        expect(result.currentPatchNumber, isNull);
      },
    );
  });

  group('OfflineSummaryDialog', () {
    Future<void> pumpDialog(
      WidgetTester tester, {
      required OfflineProjectionResult result,
      required PathId activePath,
      required VoidCallback onDismiss,
      Brightness brightness = Brightness.light,
      double textScale = 2.0,
    }) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: buildAspilosTheme(brightness: brightness),
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 640),
              textScaler: TextScaler.linear(textScale),
            ),
            child: Scaffold(
              body: OfflineSummaryDialog(
                result: result,
                activePath: activePath,
                onDismiss: onDismiss,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'renders 12h cap, boss wall, and mastery cleanly at 2.0x text scale',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        try {
          var dismissed = false;
          final result = OfflineProjectionResult(
            clockRollbackDetected: false,
            wasCappedAtMax: true,
            shouldShowModal: true,
            elapsedSeconds: 43200,
            newFloor: 19,
            newHighestFloor: 20,
            newFloorKills: 4,
            newAutoAdvance: false,
            bossesDefeated: 2,
            hitBossWall: true,
            blockedBossFloor: 20,
            gainedMaterial: BigNum.fromInt(4250),
            gainedExp: BigNum.fromInt(98000),
            newPathLevel: 100,
            newPathExp: BigNum.zero,
            newlyMastered: true,
          );

          await pumpDialog(
            tester,
            result: result,
            activePath: PathId.warrior,
            onDismiss: () => dismissed = true,
          );

          expect(tester.takeException(), isNull);
          expect(find.text('OFFLINE SUMMARY'), findsOneWidget);
          expect(find.text('12h 0m'), findsOneWidget);
          expect(find.text('[12H CAP]'), findsOneWidget);
          expect(
            find.text('Blocked at Floor 20 — Farming F19, Retry Boss ready'),
            findsOneWidget,
          );
          expect(find.text('Floor 19'), findsOneWidget);
          expect(find.text('2'), findsOneWidget);
          expect(find.text('+4.25K Iron Shavings'), findsOneWidget);
          expect(find.text('+98.00K EXP'), findsOneWidget);
          expect(find.text('Lv. 100 / 100'), findsOneWidget);
          expect(find.text('[MASTERED]'), findsOneWidget);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          final continueButton = find.text('CONTINUE');
          await tester.ensureVisible(continueButton);
          await tester.pumpAndSettle();
          await tester.tap(continueButton);
          expect(dismissed, isTrue);
        } finally {
          handle.dispose();
        }
      },
    );

    testWidgets(
      'renders clock rollback state cleanly at 2.0x text scale and passes a11y guidelines',
      (WidgetTester tester) async {
        final handle = tester.ensureSemantics();
        try {
          var dismissed = false;
          const result = OfflineProjectionResult(
            clockRollbackDetected: true,
            wasCappedAtMax: false,
            shouldShowModal: true,
            elapsedSeconds: 0,
            newFloor: 12,
            newHighestFloor: 12,
            newFloorKills: 3,
            newAutoAdvance: true,
            bossesDefeated: 0,
            hitBossWall: false,
            blockedBossFloor: null,
            gainedMaterial: BigNum.zero,
            gainedExp: BigNum.zero,
            newPathLevel: 14,
            newPathExp: BigNum.zero,
            newlyMastered: false,
          );

          await pumpDialog(
            tester,
            result: result,
            activePath: PathId.scribe,
            onDismiss: () => dismissed = true,
            brightness: Brightness.dark,
          );

          expect(tester.takeException(), isNull);
          expect(find.text('[!] CLOCK ROLLBACK DETECTED'), findsOneWidget);
          expect(find.text('0m 0s'), findsOneWidget);
          expect(find.text('[12H CAP]'), findsNothing);
          expect(find.text('[MASTERED]'), findsNothing);
          expect(find.text('+0 Oak Gall Ink'), findsOneWidget);
          expect(find.text('Lv. 14 / 100'), findsOneWidget);

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          final continueButton = find.text('CONTINUE');
          await tester.ensureVisible(continueButton);
          await tester.pumpAndSettle();
          await tester.tap(continueButton);
          expect(dismissed, isTrue);
        } finally {
          handle.dispose();
        }
      },
    );
  });
}
