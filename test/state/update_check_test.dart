import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:bonsaidroid_vibe/data/update_checker.dart';
import 'package:bonsaidroid_vibe/l10n/app_localizations.dart';
import 'package:bonsaidroid_vibe/screens/home/widgets/update_banner.dart';
import 'package:bonsaidroid_vibe/state/app_view_model.dart';

/// Stands in for GitHub and the platform: no network, no package_info.
class _FakeUpdateChecker extends UpdateChecker {
  _FakeUpdateChecker({required this.installed, this.latest});

  final int installed;
  LatestRelease? latest;
  int fetchCount = 0;

  @override
  bool get isSupported => true;

  @override
  Future<int?> installedBuildNumber() async => installed;

  @override
  Future<String?> installedVersionLabel() async => '1.0.0 (build $installed)';

  @override
  Future<LatestRelease?> fetchLatestRelease() async {
    fetchCount++;
    return latest;
  }
}

LatestRelease _release(int build) => LatestRelease(
      buildNumber: build,
      versionName: '1.0.0',
      downloadUrl: 'https://example.com/bonsaidroid-1.0.0+$build-release.apk',
    );

/// Waits for the initial load plus the update check it kicks off.
Future<void> _settle(AppViewModel vm) async {
  var attempts = 0;
  while ((vm.isLoading || vm.isCheckingForUpdates) && attempts < 50) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    attempts++;
  }
  // One more turn so the fire-and-forget check after loading has started
  // and finished.
  await Future<void>.delayed(const Duration(milliseconds: 50));
  while (vm.isCheckingForUpdates && attempts < 100) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    attempts++;
  }
}

void main() {
  group('LatestRelease.fromGitHubJson', () {
    test('reads the build number from the tag and prefers the release APK', () {
      final release = LatestRelease.fromGitHubJson({
        'tag_name': 'v1.0.0-build.111',
        'html_url': 'https://github.com/o/r/releases/tag/v1.0.0-build.111',
        'assets': [
          {
            'name': 'bonsaidroid-1.0.0+111.ipa',
            'browser_download_url': 'https://github.com/o/r/a.ipa',
          },
          {
            'name': 'bonsaidroid-1.0.0+111-debugkey.apk',
            'browser_download_url': 'https://github.com/o/r/debug.apk',
          },
          {
            'name': 'bonsaidroid-1.0.0+111-release.apk',
            'browser_download_url': 'https://github.com/o/r/release.apk',
          },
        ],
      })!;
      expect(release.buildNumber, 111);
      expect(release.versionName, '1.0.0');
      expect(release.downloadUrl, 'https://github.com/o/r/release.apk');
    });

    test('falls back to the release page when there is no APK', () {
      final release = LatestRelease.fromGitHubJson({
        'tag_name': 'v1.2.0-build.205',
        'html_url': 'https://github.com/o/r/releases/tag/v1.2.0-build.205',
        'assets': [],
      })!;
      expect(release.buildNumber, 205);
      expect(release.versionName, '1.2.0');
      expect(release.downloadUrl,
          'https://github.com/o/r/releases/tag/v1.2.0-build.205');
    });

    test('ignores tags that do not follow the CI scheme', () {
      expect(
        LatestRelease.fromGitHubJson(
            {'tag_name': 'v1.0.0', 'html_url': 'https://github.com/o/r'}),
        isNull,
      );
      expect(LatestRelease.fromGitHubJson({'message': 'Not Found'}), isNull);
    });
  });

  group('AppViewModel update check', () {
    setUpAll(() {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('offers a newer release', () async {
      final checker = _FakeUpdateChecker(installed: 111, latest: _release(112));
      final vm = AppViewModel(updateChecker: checker);
      await _settle(vm);
      expect(vm.availableUpdate?.buildNumber, 112);
      expect(vm.showUpdateNotice, isTrue);
      expect(vm.installedVersionLabel, '1.0.0 (build 111)');
    });

    test('stays quiet when the installed build is the latest', () async {
      final checker = _FakeUpdateChecker(installed: 112, latest: _release(112));
      final vm = AppViewModel(updateChecker: checker);
      await _settle(vm);
      expect(vm.availableUpdate, isNull);
      expect(vm.showUpdateNotice, isFalse);
    });

    test('fails silently offline and retries on the next launch', () async {
      final checker = _FakeUpdateChecker(installed: 111);
      final vm = AppViewModel(updateChecker: checker);
      await _settle(vm);
      expect(vm.availableUpdate, isNull);
      expect(checker.fetchCount, 1);

      checker.latest = _release(113);
      final next = AppViewModel(updateChecker: checker);
      await _settle(next);
      expect(checker.fetchCount, 2);
      expect(next.availableUpdate?.buildNumber, 113);
    });

    test('checks at most once a day but keeps showing the cached result',
        () async {
      final checker = _FakeUpdateChecker(installed: 111, latest: _release(112));
      await _settle(AppViewModel(updateChecker: checker));
      expect(checker.fetchCount, 1);

      // Next launch, offline: no new request, the notice still shows.
      checker.latest = null;
      final next = AppViewModel(updateChecker: checker);
      await _settle(next);
      expect(checker.fetchCount, 1);
      expect(next.showUpdateNotice, isTrue);

      // A manual check from Settings always goes to GitHub.
      checker.latest = _release(114);
      expect(await next.checkForUpdates(force: true), isTrue);
      expect(checker.fetchCount, 2);
      expect(next.availableUpdate?.buildNumber, 114);
    });

    test('"Not now" hides the notice until an even newer release', () async {
      final checker = _FakeUpdateChecker(installed: 111, latest: _release(112));
      final vm = AppViewModel(updateChecker: checker);
      await _settle(vm);
      await vm.dismissUpdateNotice();
      expect(vm.showUpdateNotice, isFalse);
      expect(vm.availableUpdate?.buildNumber, 112);

      final relaunched = AppViewModel(updateChecker: checker);
      await _settle(relaunched);
      expect(relaunched.showUpdateNotice, isFalse);

      checker.latest = _release(113);
      await relaunched.checkForUpdates(force: true);
      expect(relaunched.showUpdateNotice, isTrue);
    });
  });

  testWidgets('UpdateBanner shows the build and both actions', (tester) async {
    var downloads = 0;
    var dismissals = 0;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: UpdateBanner(
          update: _release(112),
          onDownload: () => downloads++,
          onDismiss: () => dismissals++,
        ),
      ),
    ));
    expect(find.text('Nueva versión disponible'), findsOneWidget);
    expect(find.textContaining('build 112'), findsOneWidget);
    await tester.tap(find.text('Descargar'));
    await tester.tap(find.text('Ahora no'));
    expect(downloads, 1);
    expect(dismissals, 1);
  });
}
