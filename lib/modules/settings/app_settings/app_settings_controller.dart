import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application settings state holder for theme mode and locale preferences.
class SettingsController extends ChangeNotifier {
  static const _isDarkModeKey = 'isDarkMode';
  static const _languageCodeKey = 'languageCode';
  static const _countryCodeKey = 'countryCode';

  bool _isDarkMode = false;
  Locale _locale = const Locale('en');

  /// Whether dark theme mode is enabled.
  bool get isDarkMode => _isDarkMode;

  /// Active application [Locale].
  Locale get locale => _locale;

  /// Loads persisted theme and locale settings from [SharedPreferences] and
  /// notifies listeners.
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_isDarkModeKey) ?? false;

    final langCode = prefs.getString(_languageCodeKey) ?? 'en';
    final countryCode = prefs.getString(_countryCodeKey);
    _locale = Locale(langCode, countryCode);

    notifyListeners();
  }

  /// Updates the dark mode preference, notifies listeners, and persists the
  /// value.
  Future<void> toggleTheme({required bool isDarkMode}) async {
    _isDarkMode = isDarkMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isDarkModeKey, isDarkMode);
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