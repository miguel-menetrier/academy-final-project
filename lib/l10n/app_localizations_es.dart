// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get testPageTitle => 'Página de Prueba';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get testContent =>
      '¡Esta página verifica que tu tema y idioma persisten globalmente!';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get appSettings => 'Configuración de la Aplicación';

  @override
  String get storeSettings => 'Configuración de la Tienda';
}
