import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

/// GitHub repository whose Releases the CI workflow publishes to
/// (`.github/workflows/build.yml`, tag `v<version>-build.<n>`).
const kReleasesRepo = 'scruz84/bonsaidroid-vibe';

/// The newest published release, as far as the update check is concerned.
class LatestRelease {
  const LatestRelease({
    required this.buildNumber,
    required this.versionName,
    required this.downloadUrl,
  });

  /// CI build number (`run_number + offset`), the part that always increases.
  final int buildNumber;

  /// Human-readable version from the tag, e.g. `1.0.0`.
  final String versionName;

  /// Direct link to the signed APK, or the release page if it has none.
  final String downloadUrl;

  /// Parses the body of `GET /repos/{repo}/releases/latest`. Returns `null`
  /// when the tag doesn't follow the `v<version>-build.<n>` scheme.
  static LatestRelease? fromGitHubJson(Map<String, dynamic> json) {
    final tag = json['tag_name'];
    if (tag is! String) return null;
    final match = RegExp(r'^v?(.+)-build\.(\d+)$').firstMatch(tag.trim());
    if (match == null) return null;
    final buildNumber = int.tryParse(match.group(2)!);
    if (buildNumber == null) return null;

    final assets = (json['assets'] as List?)?.whereType<Map>() ?? const [];
    String? apkUrl;
    // Prefer the APK signed with the release key (updates in place); fall
    // back to any other APK, then to the release page itself.
    for (final suffix in ['-release.apk', '.apk']) {
      for (final asset in assets) {
        final name = asset['name'];
        final url = asset['browser_download_url'];
        if (name is String && url is String && name.endsWith(suffix)) {
          apkUrl = url;
          break;
        }
      }
      if (apkUrl != null) break;
    }
    final pageUrl = json['html_url'];
    final downloadUrl = apkUrl ?? (pageUrl is String ? pageUrl : null);
    if (downloadUrl == null || !downloadUrl.startsWith('https://')) return null;

    return LatestRelease(
      buildNumber: buildNumber,
      versionName: match.group(1)!,
      downloadUrl: downloadUrl,
    );
  }
}

/// Asks GitHub for the newest release and reports the installed build.
///
/// Only Android checks for updates: the APK is sideloaded from the GitHub
/// Release, whereas the iOS build can't be installed from there. Every
/// failure (no network, timeout, rate limit, unexpected JSON) yields `null`
/// so the offline-first app never shows an error for it.
class UpdateChecker {
  const UpdateChecker();

  bool get isSupported => Platform.isAndroid;

  Future<int?> installedBuildNumber() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber);
    } catch (_) {
      return null;
    }
  }

  Future<String?> installedVersionLabel() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (build ${info.buildNumber})';
    } catch (_) {
      return null;
    }
  }

  Future<LatestRelease?> fetchLatestRelease() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client
          .getUrl(Uri.https('api.github.com', '/repos/$kReleasesRepo/releases/latest'))
          .timeout(const Duration(seconds: 15));
      request.headers
        ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
        ..set(HttpHeaders.userAgentHeader, 'BonsaiDroid-app');
      final response = await request.close().timeout(const Duration(seconds: 15));
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      final json = jsonDecode(body);
      return json is Map<String, dynamic> ? LatestRelease.fromGitHubJson(json) : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
