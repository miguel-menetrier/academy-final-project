// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get testPageTitle => 'Página de Teste';

  @override
  String get darkMode => 'Modo Escuro';

  @override
  String get language => 'Idioma';

  @override
  String get testContent =>
      'Esta página verifica se o seu tema e idioma persistem globalmente!';

  @override
  String get homeTitle => 'Pagina Inicial';

  @override
  String get appSettings => 'Configurações do aplicativo';

  @override
  String get storeSettings => 'Configurações da loja';
}
