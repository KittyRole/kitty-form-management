import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitty_form_management/l10n/l10n.dart';
import 'package:kitty_form_management/models/field_def.dart';

void main() {
  tearDown(() => setAppLocale(supportedAppLocales.first));

  test('zh and en ARB files have the same keys', () {
    Set<String> keys(String f) =>
        (jsonDecode(File(f).readAsStringSync()) as Map).keys
            .cast<String>()
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('lib/l10n/app_en.arb'), keys('lib/l10n/app_zh.arb'));
  });

  test('switching to English translates UI and the Other option', () {
    setAppLocale(const Locale('en'));
    expect(l10n.settings, 'Settings');
    expect(optionLabel(otherOption), 'Other');
    expect(const ChoiceValue([otherOption], 'x').display(), 'Other：x');
    setAppLocale(supportedAppLocales.first);
    expect(l10n.settings, '設定');
  });

  test('resolveAppLocale', () {
    expect(resolveAppLocale(null, const Locale('en')).languageCode, 'en');
    expect(resolveAppLocale(null, const Locale('ja')).languageCode, 'zh');
    expect(resolveAppLocale('en', const Locale('zh')).languageCode, 'en');
  });
}
