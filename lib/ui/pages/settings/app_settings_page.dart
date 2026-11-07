import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../modules/settings/app_settings/app_settings_controller.dart';

class AppSettingsPage extends StatelessWidget {
  final SettingsController controller;

  const AppSettingsPage({super.key, required this.controller});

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
            onChanged: controller.toggleTheme,
          ),
          const Divider(),
          ListTile(
            title: Text(loc.language),
            trailing: DropdownButton<Locale>(
              value: controller.locale,
              items: const [
                DropdownMenuItem(value: Locale('en'), child: Text('English')),
                DropdownMenuItem(
                  value: Locale('pt', 'BR'),
                  child: Text('Português (BR)'),
                ),
                DropdownMenuItem(value: Locale('es'), child: Text('Español')),
              ],
              onChanged: (newLocale) {
                if (newLocale != null) {
                  controller.changeLocale(newLocale);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
