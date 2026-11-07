// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get testPageTitle => 'Test Page';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get testContent =>
      'This page verifies that your theme and language settings persist globally!';

  @override
  String get homeTitle => 'Home';

  @override
  String get appSettings => 'App Settings';

  @override
  String get storeSettings => 'Store Settings';
}
