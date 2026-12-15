import 'dart:convert';
import 'dart:io';

/// A newer release found on GitHub.
class UpdateInfo {
  final String version; // e.g. 0.2.0
  final String pageUrl; // release page
  final String? downloadUrl; // asset for this platform, if any
  final String notes;
  const UpdateInfo(this.version, this.pageUrl, this.downloadUrl, this.notes);
}

/// Checks GitHub Releases for a newer version. Sends one anonymous GET to the
/// GitHub API; no user data is sent.
class UpdateService {
  /// Where releases are published. Must be readable without login (a public
  /// repository) for the check to work.
  static const repo = 'KittyRole/kitty-form-management';

  /// The Android app has no network permission, so it never checks.
  static bool get supported => !Platform.isAndroid;

  /// Returns the newer release, or null when up to date.
  /// Throws [UpdateCheckException] when the check cannot be completed.
  static Future<UpdateInfo?> check(String currentVersion) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(
        Uri.https('api.github.com', '/repos/$repo/releases/latest'),
      );
      req.headers
        ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
        ..set(HttpHeaders.userAgentHeader, 'kitty-form-management-app');
      final res = await req.close().timeout(const Duration(seconds: 15));
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode != 200) {
        throw UpdateCheckException('HTTP ${res.statusCode}');
      }
      return parseRelease(
        jsonDecode(body) as Map<String, dynamic>,
        currentVersion,
        platformKey(),
      );
    } on UpdateCheckException {
      rethrow;
    } catch (e) {
      throw UpdateCheckException('$e');
    } finally {
      client.close(force: true);
    }
  }

  static String platformKey() {
    if (Platform.isAndroid) return 'android';
    if (Platform.isWindows) return 'windows';
    if (Platform.isLinux) return 'linux';
    if (Platform.isMacOS) return 'macos';
    return 'other';
  }

  /// Pure parsing logic (tested): newer release + matching download asset.
  static UpdateInfo? parseRelease(
    Map<String, dynamic> release,
    String currentVersion,
    String platform,
  ) {
    if (release['draft'] == true || release['prerelease'] == true) return null;
    final tag = (release['tag_name'] as String? ?? '').replaceFirst('v', '');
    if (!isNewer(tag, currentVersion)) return null;
    final assets = (release['assets'] as List? ?? [])
        .cast<Map>()
        .map((a) => (a['name'] as String, a['browser_download_url'] as String))
        .toList();
    final suffix = switch (platform) {
      'android' => '-android-arm64-v8a.apk',
      'windows' => '-windows-x64-setup.exe',
      'linux' => '-linux-x64.tar.gz',
      _ => null,
    };
    String? url;
    if (suffix != null) {
      for (final (name, link) in assets) {
        if (name.endsWith(suffix)) url = link;
      }
    }
    return UpdateInfo(
      tag,
      release['html_url'] as String? ?? 'https://github.com/$repo/releases',
      url,
      release['body'] as String? ?? '',
    );
  }

  /// Semantic version comparison on major.minor.patch (build suffix ignored).
  static bool isNewer(String candidate, String current) {
    List<int> parts(String v) {
      final core = v.split(RegExp(r'[+-]')).first;
      final p = core.split('.').map((x) => int.tryParse(x) ?? 0).toList();
      while (p.length < 3) {
        p.add(0);
      }
      return p;
    }

    if (candidate.isEmpty) return false;
    final a = parts(candidate), b = parts(current);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i] > b[i];
    }
    return false;
  }
}

class UpdateCheckException implements Exception {
  final String message;
  UpdateCheckException(this.message);
  @override
  String toString() => message;
}
