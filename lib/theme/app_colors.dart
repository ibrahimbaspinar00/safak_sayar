import 'package:flutter/material.dart';

@immutable
class AppColorSystem {
  const AppColorSystem({
    required this.colorScheme,
    required this.scaffoldBackground,
    required this.appBarBackground,
    required this.cardBackground,
    required this.dialogBackground,
    required this.bottomSheetBackground,
    required this.inputFill,
    required this.navigationIndicator,
    required this.navigationShadow,
    required this.actionShadow,
    required this.dividerColor,
    required this.snackBackground,
    required this.snackForeground,
    required this.activeIcon,
    required this.inactiveIcon,
    required this.passiveText,
    required this.switchTrackOff,
    required this.switchThumbOff,
    required this.checkboxBorder,
    required this.navigationHeight,
    required this.cardRadius,
    required this.inputRadius,
    required this.buttonRadius,
  });

  final ColorScheme colorScheme;
  final Color scaffoldBackground;
  final Color appBarBackground;
  final Color cardBackground;
  final Color dialogBackground;
  final Color bottomSheetBackground;
  final Color inputFill;
  final Color navigationIndicator;
  final Color navigationShadow;
  final Color actionShadow;
  final Color dividerColor;
  final Color snackBackground;
  final Color snackForeground;
  final Color activeIcon;
  final Color inactiveIcon;
  final Color passiveText;
  final Color switchTrackOff;
  final Color switchThumbOff;
  final Color checkboxBorder;
  final double navigationHeight;
  final double cardRadius;
  final double inputRadius;
  final double buttonRadius;

  factory AppColorSystem.light() {
    return const AppColorSystem(
      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: Color(0xFF2B64D6),
        onPrimary: Color(0xFFFFFFFF),
        secondary: Color(0xFF506887),
        onSecondary: Color(0xFFFFFFFF),
        tertiary: Color(0xFF0A866F),
        onTertiary: Color(0xFFFFFFFF),
        error: Color(0xFFB3261E),
        onError: Color(0xFFFFFFFF),
        surface: Color(0xFFFDFEFF),
        onSurface: Color(0xFF111A2D),
        primaryContainer: Color(0xFFDCE8FF),
        onPrimaryContainer: Color(0xFF0C2958),
        secondaryContainer: Color(0xFFD8E5F7),
        onSecondaryContainer: Color(0xFF1E2D42),
        tertiaryContainer: Color(0xFFC8F5E9),
        onTertiaryContainer: Color(0xFF00463B),
        errorContainer: Color(0xFFF9DEDC),
        onErrorContainer: Color(0xFF410E0B),
        surfaceDim: Color(0xFFE4ECF7),
        surfaceBright: Color(0xFFFFFFFF),
        surfaceContainerLowest: Color(0xFFFFFFFF),
        surfaceContainerLow: Color(0xFFF7FAFF),
        surfaceContainer: Color(0xFFF0F5FD),
        surfaceContainerHigh: Color(0xFFEBF1FA),
        surfaceContainerHighest: Color(0xFFE4ECF7),
        onSurfaceVariant: Color(0xFF4F6077),
        outline: Color(0xFF7386A2),
        outlineVariant: Color(0xFFC7D3E5),
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: Color(0xFF1B2436),
        onInverseSurface: Color(0xFFF4F7FD),
        inversePrimary: Color(0xFFA9C9FF),
      ),
      scaffoldBackground: Color(0xFFF1F6FD),
      appBarBackground: Color(0xFFF8FBFF),
      cardBackground: Color(0xFFFDFEFF),
      dialogBackground: Color(0xFFFDFEFF),
      bottomSheetBackground: Color(0xFFF7FAFF),
      inputFill: Color(0xFFF2F7FF),
      navigationIndicator: Color(0xFFCDDFFF),
      navigationShadow: Color(0xFF7F98BC),
      actionShadow: Color(0xFF8EA5C8),
      dividerColor: Color(0xFFD4E0EF),
      snackBackground: Color(0xFF202F46),
      snackForeground: Color(0xFFF3F7FF),
      activeIcon: Color(0xFF245DC5),
      inactiveIcon: Color(0xFF5E7495),
      passiveText: Color(0xFF657A95),
      switchTrackOff: Color(0xFFD8E3F4),
      switchThumbOff: Color(0xFFFFFFFF),
      checkboxBorder: Color(0xFF7A8FAE),
      navigationHeight: 76,
      cardRadius: 22,
      inputRadius: 16,
      buttonRadius: 16,
    );
  }

  factory AppColorSystem.dark() {
    return const AppColorSystem(
      colorScheme: ColorScheme(
        brightness: Brightness.dark,
        primary: Color(0xFF8DBBFF),
        onPrimary: Color(0xFF08264F),
        secondary: Color(0xFFB7CBE8),
        onSecondary: Color(0xFF1D2D45),
        tertiary: Color(0xFF7FE8D6),
        onTertiary: Color(0xFF003B33),
        error: Color(0xFFFFB4AB),
        onError: Color(0xFF690005),
        surface: Color(0xFF141D2C),
        onSurface: Color(0xFFE9EEF9),
        primaryContainer: Color(0xFF1A3F72),
        onPrimaryContainer: Color(0xFFD7E7FF),
        secondaryContainer: Color(0xFF2D405C),
        onSecondaryContainer: Color(0xFFD8E5FB),
        tertiaryContainer: Color(0xFF105248),
        onTertiaryContainer: Color(0xFFA7F8EB),
        errorContainer: Color(0xFF93000A),
        onErrorContainer: Color(0xFFFFDAD6),
        surfaceDim: Color(0xFF0B1220),
        surfaceBright: Color(0xFF303A4D),
        surfaceContainerLowest: Color(0xFF080E18),
        surfaceContainerLow: Color(0xFF111927),
        surfaceContainer: Color(0xFF182132),
        surfaceContainerHigh: Color(0xFF212B3D),
        surfaceContainerHighest: Color(0xFF2D374A),
        onSurfaceVariant: Color(0xFFB4C0D1),
        outline: Color(0xFF8897AC),
        outlineVariant: Color(0xFF3A4559),
        shadow: Color(0xFF000000),
        scrim: Color(0xFF000000),
        inverseSurface: Color(0xFFE9EEF9),
        onInverseSurface: Color(0xFF192435),
        inversePrimary: Color(0xFF2A64BC),
      ),
      scaffoldBackground: Color(0xFF090F1A),
      appBarBackground: Color(0xFF101A2B),
      cardBackground: Color(0xFF151F31),
      dialogBackground: Color(0xFF1A2537),
      bottomSheetBackground: Color(0xFF162032),
      inputFill: Color(0xFF1A263A),
      navigationIndicator: Color(0xFF284E81),
      navigationShadow: Color(0xFF040911),
      actionShadow: Color(0xFF02060E),
      dividerColor: Color(0xFF314055),
      snackBackground: Color(0xFF273A55),
      snackForeground: Color(0xFFE9F0FD),
      activeIcon: Color(0xFF8DBBFF),
      inactiveIcon: Color(0xFFA0B4D0),
      passiveText: Color(0xFFA9B9CE),
      switchTrackOff: Color(0xFF2F3E53),
      switchThumbOff: Color(0xFFB9C7DA),
      checkboxBorder: Color(0xFF90A0B6),
      navigationHeight: 74,
      cardRadius: 18,
      inputRadius: 14,
      buttonRadius: 14,
    );
  }
}
