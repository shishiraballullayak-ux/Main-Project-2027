import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

// Not AppLocalizations.localizationsDelegates: that one carries the Material
// strings for flutter/material.dart, while this app uses material_ui.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

/// Languages a customer can choose, each labelled in its own script.
/// The codes must match the ones accepted by the backend.
const appLanguages = <({String code, String name})>[
  (code: 'en', name: 'English'),
  (code: 'hi', name: 'हिन्दी'),
  (code: 'kn', name: 'ಕನ್ನಡ'),
  (code: 'ml', name: 'മലയാളം'),
  (code: 'ta', name: 'தமிழ்'),
  (code: 'te', name: 'తెలుగు'),
  (code: 'mr', name: 'मराठी'),
  (code: 'bn', name: 'বাংলা'),
  (code: 'gu', name: 'ગુજરાતી'),
  (code: 'pa', name: 'ਪੰਜਾਬੀ'),
  (code: 'or', name: 'ଓଡ଼ିଆ'),
  (code: 'ur', name: 'اردو'),
  (code: 'as', name: 'অসমীয়া'),
];

/// The language of the whole app. It follows the signed-in customer's saved
/// choice and is English when nobody is signed in.
final appLocale = ValueNotifier<Locale>(const Locale('en'));

void applyLanguage(String code) {
  final supported = appLanguages.any((language) => language.code == code);
  appLocale.value = Locale(supported ? code : 'en');
}
