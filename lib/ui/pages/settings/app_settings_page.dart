import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../modules/settings/app_settings/app_settings_controller.dart';

/// Application settings screen for toggling dark mode and selecting the app
/// display [Locale].
class AppSettingsPage extends StatelessWidget {
  /// Controller managing theme mode and locale state.
  final SettingsController controller;

  /// Creates an [AppSettingsPage] backed by [controller].
  const AppSettingsPage({super.key, required this.controller});

  static const List<({Locale locale, String label})> _supportedLocales = [
    (locale: Locale('en'), label: 'English'),
    (locale: Locale('pt', 'BR'), label: 'Português (BR)'),
    (locale: Locale('es'), label: 'Español'),
  ];

  void _onDarkModeChanged(bool value) {
    unawaited(controller.toggleTheme(isDarkMode: value));
  }

  void _onLocaleChanged(Locale? newLocale) {
    if (newLocale != null) {
      unawaited(controller.changeLocale(newLocale));
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(loc.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          SwitchListTile(
            title: Text(loc.darkMode),
            value: controller.isDarkMode,
            onChanged: _onDarkModeChanged,
          ),
          const Divider(),
          ListTile(
            title: Text(loc.language),
            trailing: DropdownButton<Locale>(
              value: controller.locale,
              items: _supportedLocales
                  .map(
                    (entry) => DropdownMenuItem<Locale>(
                  value: entry.locale,
                  child: Text(entry.label),
                ),
              )
                  .toList(),
              onChanged: _onLocaleChanged,
            ),
          ),
        ],
      ),
    );
  }
}