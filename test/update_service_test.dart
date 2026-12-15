import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/services/update_service.dart';

void main() {
  test('isNewer compares major.minor.patch', () {
    expect(UpdateService.isNewer('0.2.0', '0.1.0'), isTrue);
    expect(UpdateService.isNewer('0.1.10', '0.1.9'), isTrue);
    expect(UpdateService.isNewer('1.0.0', '0.9.9'), isTrue);
    expect(UpdateService.isNewer('0.1.0', '0.1.0'), isFalse);
    expect(UpdateService.isNewer('0.1.0+5', '0.1.0'), isFalse);
    expect(UpdateService.isNewer('0.0.9', '0.1.0'), isFalse);
    expect(UpdateService.isNewer('', '0.1.0'), isFalse);
  });

  final release = {
    'tag_name': 'v0.2.0',
    'html_url': 'https://example.test/r/v0.2.0',
    'body': 'notes',
    'assets': [
      for (final n in [
        'kfm-0.2.0-android-arm64-v8a.apk',
        'kfm-0.2.0-android-armeabi-v7a.apk',
        'kfm-0.2.0-windows-x64-setup.exe',
        'kfm-0.2.0-windows-x64.exe',
        'kfm-0.2.0-linux-x64.tar.gz',
        'kfm_0.2.0_amd64.deb',
      ])
        {'name': n, 'browser_download_url': 'https://dl.test/$n'},
    ],
  };

  test('picks the right asset per platform', () {
    String? url(String p) =>
        UpdateService.parseRelease(release, '0.1.0', p)?.downloadUrl;
    expect(url('android'), endsWith('arm64-v8a.apk'));
    expect(url('windows'), endsWith('-setup.exe'));
    expect(url('linux'), endsWith('-linux-x64.tar.gz'));
    expect(url('macos'), isNull); // falls back to the release page
    expect(
      UpdateService.parseRelease(release, '0.1.0', 'macos')!.pageUrl,
      'https://example.test/r/v0.2.0',
    );
  });

  test('no update when current or prerelease', () {
    expect(UpdateService.parseRelease(release, '0.2.0', 'linux'), isNull);
    expect(
      UpdateService.parseRelease(
        {...release, 'prerelease': true},
        '0.1.0',
        'linux',
      ),
      isNull,
    );
  });
}
