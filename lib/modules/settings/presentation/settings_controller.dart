import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsController extends ChangeNotifier {
  static const String _themeKey = 'isDarkMode';
  static const String _languageCodeKey = 'languageCode';
  static const String _countryCodeKey = 'countryCode';

  bool _isDarkMode = false;
  Locale _locale = const Locale('en');

  bool get isDarkMode => _isDarkMode;

  Locale get locale => _locale;

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_themeKey) ?? false;

    final languageCode = prefs.getString(_languageCodeKey) ?? 'en';
    final countryCode = prefs.getString(_countryCodeKey);

    _locale = Locale(languageCode, countryCode);

    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
  }

  Future<void> changeLocale(Locale newLocale) async {
    _locale = newLocale;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_languageCodeKey, newLocale.languageCode);

    if (newLocale.countryCode != null) {
      await prefs.setString(_countryCodeKey, newLocale.countryCode!);
    } else {
      await prefs.remove(_countryCodeKey);
    }
  }
}
