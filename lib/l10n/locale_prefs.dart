import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:shared_preferences/shared_preferences.dart';

const _localePrefsKey = 'app_locale';

/// Supported app locales.
const supportedAppLocales = [Locale('en'), Locale('pt')];

/// Resolves initial locale: saved preference, else device if en/pt, else en.
Future<Locale> loadSavedLocale() async {
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString(_localePrefsKey);
  if (code == 'en' || code == 'pt') {
    return Locale(code!);
  }
  return localeFromDevice();
}

Locale localeFromDevice() {
  final device = PlatformDispatcher.instance.locale;
  final language = device.languageCode.toLowerCase();
  if (language == 'pt') return const Locale('pt');
  if (language == 'en') return const Locale('en');
  return const Locale('en');
}

Future<void> saveLocale(Locale locale) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_localePrefsKey, locale.languageCode);
}
