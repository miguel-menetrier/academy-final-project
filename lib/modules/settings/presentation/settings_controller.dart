import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application settings controller managing theme mode and locale persistence.
class SettingsController extends ChangeNotifier {
  static const String _themeKey = 'isDarkMode';
  static const String _languageCodeKey = 'languageCode';
  static const String _countryCodeKey = 'countryCode';

  bool _isDarkMode = false;
  Locale _locale = const Locale('en');

  /// Whether dark theme mode is active.
  bool get isDarkMode => _isDarkMode;

  /// Active application [Locale].
  Locale get locale => _locale;

  /// Loads persisted theme and locale values from [SharedPreferences] and
  /// notifies listeners.
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    _isDarkMode = prefs.getBool(_themeKey) ?? false;

    final languageCode = prefs.getString(_languageCodeKey) ?? 'en';
    final countryCode = prefs.getString(_countryCodeKey);

    _locale = Locale(languageCode, countryCode);

    notifyListeners();
  }

  /// Updates dark mode state, notifies listeners, and persists the preference.
  Future<void> toggleTheme({required bool isDarkMode}) async {
    _isDarkMode = isDarkMode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkMode);
  }

  /// Updates the active [newLocale], notifies listeners, and persists the
  /// language and optional country code.
  Future<void> changeLocale(Locale newLocale) async {
    if (_locale == newLocale) {
      return;
    }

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