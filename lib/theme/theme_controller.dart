import 'package:flutter/material.dart';

@immutable
class ThemeOption {
  const ThemeOption({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final ThemeMode mode;
  final String title;
  final String subtitle;
  final IconData icon;
}

class ThemeController {
  const ThemeController._();

  static const ThemeMode defaultThemeMode = ThemeMode.dark;

  static const List<ThemeOption> options = <ThemeOption>[
    ThemeOption(
      mode: ThemeMode.dark,
      title: 'Koyu Tema',
      subtitle: 'Göz yormayan koyu görünüm',
      icon: Icons.dark_mode_rounded,
    ),
    ThemeOption(
      mode: ThemeMode.light,
      title: 'Açık Tema',
      subtitle: 'Ferah ve sade görünüm',
      icon: Icons.light_mode_rounded,
    ),
    ThemeOption(
      mode: ThemeMode.system,
      title: 'Sistem Ayarı',
      subtitle: 'Cihaz ayarına göre otomatik',
      icon: Icons.brightness_auto_rounded,
    ),
  ];

  static String encode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.system:
        return 'system';
    }
  }

  static ThemeMode decode(String? value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return defaultThemeMode;
    }
  }

  static String displayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'Koyu Tema';
      case ThemeMode.light:
        return 'Açık Tema';
      case ThemeMode.system:
        return 'Sistem Ayarı';
    }
  }
}
