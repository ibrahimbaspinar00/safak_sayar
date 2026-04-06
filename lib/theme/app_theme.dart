import 'package:flutter/material.dart';

import 'app_theme_factory.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get lightTheme => AppThemeFactory.buildLightTheme();

  static ThemeData get darkTheme => AppThemeFactory.buildDarkTheme();
}
