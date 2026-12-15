import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Supported UI languages.
const supportedAppLocales = [
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
  Locale('en'),
];

AppLocalizations _current = lookupAppLocalizations(supportedAppLocales.first);

/// Current translations. A global so that models and services (which have no
/// BuildContext) can use it too; the app updates it when the language changes.
AppLocalizations get l10n => _current;

/// Pick the app locale: [chosen] ('zh' / 'en') or the system language.
Locale resolveAppLocale(String? chosen, Locale system) {
  final code = chosen ?? system.languageCode;
  return code == 'en' ? supportedAppLocales[1] : supportedAppLocales[0];
}

void setAppLocale(Locale locale) =>
    _current = lookupAppLocalizations(Locale(locale.languageCode));
