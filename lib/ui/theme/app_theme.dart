import 'package:flutter/material.dart';

/// Shared light and dark [ThemeData] configurations for the application.
abstract final class AppTheme {
  static const Color _seedColor = Colors.indigo;

  static final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.light,
  );

  static final ColorScheme _darkColorScheme = ColorScheme.fromSeed(
    seedColor: _seedColor,
    brightness: Brightness.dark,
  );

  /// Material 3 light theme used when dark mode is disabled.
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: _lightColorScheme,
    scaffoldBackgroundColor: Colors.grey[50],
  );

  /// Material 3 dark theme used when dark mode is enabled.
  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: _darkColorScheme,
    scaffoldBackgroundColor: Colors.grey[900],
  );
}