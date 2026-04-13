import 'package:flutter/material.dart';

import 'app_theme_factory.dart';

class AppTheme {
  const AppTheme._();

  static final ThemeData _lightTheme = AppThemeFactory.buildLightTheme();
  static final ThemeData _darkTheme = AppThemeFactory.buildDarkTheme();

  static ThemeData get lightTheme => _lightTheme;
  static ThemeData get darkTheme => _darkTheme;
}
