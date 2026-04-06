import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_theme_tokens.dart';

class AppThemeFactory {
  const AppThemeFactory._();

  static ThemeData buildLightTheme() {
    return _buildTheme(
      palette: AppColorSystem.light(),
      tokens: AppThemeTokens.light(),
      isDark: false,
    );
  }

  static ThemeData buildDarkTheme() {
    return _buildTheme(
      palette: AppColorSystem.dark(),
      tokens: AppThemeTokens.dark(),
      isDark: true,
    );
  }

  static ThemeData _buildTheme({
    required AppColorSystem palette,
    required AppThemeTokens tokens,
    required bool isDark,
  }) {
    final scheme = palette.colorScheme;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: scheme.brightness,
      visualDensity: VisualDensity.standard,
    );

    final textTheme = _buildTextTheme(
      base.textTheme,
      scheme: scheme,
      palette: palette,
      isDark: isDark,
    );

    return base.copyWith(
      extensions: <ThemeExtension<dynamic>>[tokens],
      scaffoldBackgroundColor: palette.scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: _buildAppBarTheme(
        textTheme: textTheme,
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      cardTheme: _buildCardTheme(
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      navigationBarTheme: _buildNavigationBarTheme(
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      inputDecorationTheme: _buildInputDecorationTheme(
        scheme: scheme,
        palette: palette,
      ),
      elevatedButtonTheme: _buildElevatedButtonTheme(
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      filledButtonTheme: _buildFilledButtonTheme(
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      outlinedButtonTheme: _buildOutlinedButtonTheme(
        scheme: scheme,
        palette: palette,
      ),
      textButtonTheme: _buildTextButtonTheme(scheme: scheme),
      switchTheme: _buildSwitchTheme(scheme: scheme, palette: palette),
      dividerTheme: DividerThemeData(
        color: palette.dividerColor,
        thickness: isDark ? 1.1 : 1,
      ),
      snackBarTheme: _buildSnackBarTheme(
        textTheme: textTheme,
        scheme: scheme,
        palette: palette,
      ),
      dialogTheme: _buildDialogTheme(
        textTheme: textTheme,
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      bottomSheetTheme: _buildBottomSheetTheme(
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
      checkboxTheme: _buildCheckboxTheme(scheme: scheme, palette: palette),
      listTileTheme: _buildListTileTheme(
        textTheme: textTheme,
        scheme: scheme,
        palette: palette,
      ),
      iconTheme: IconThemeData(color: palette.inactiveIcon, size: 22),
      popupMenuTheme: _buildPopupMenuTheme(
        textTheme: textTheme,
        scheme: scheme,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: tokens.progressTrack,
        circularTrackColor: tokens.progressTrack.withValues(
          alpha: isDark ? 0.56 : 0.44,
        ),
      ),
      datePickerTheme: _buildDatePickerTheme(
        textTheme: textTheme,
        scheme: scheme,
        palette: palette,
        isDark: isDark,
      ),
    );
  }

  static TextTheme _buildTextTheme(
    TextTheme base, {
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    final themedBase = base.apply(
      displayColor: scheme.onSurface,
      bodyColor: scheme.onSurface,
    );

    return themedBase.copyWith(
      headlineLarge: TextStyle(
        fontSize: isDark ? 42 : 40,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.45 : -0.8,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: isDark ? 34 : 32,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: isDark ? -0.2 : -0.45,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 24,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: isDark ? 0.15 : -0.15,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: isDark ? 0.12 : 0,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: isDark ? 1.45 : 1.42,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: isDark ? 1.42 : 1.38,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: scheme.onSurface.withValues(alpha: 0.95),
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.35,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: palette.passiveText,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: isDark ? 0.24 : 0.18,
        color: scheme.onSurface,
      ),
    );
  }

  static AppBarTheme _buildAppBarTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return AppBarTheme(
      centerTitle: false,
      backgroundColor: palette.appBarBackground.withValues(
        alpha: isDark ? 0.95 : 0.94,
      ),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: isDark ? 9 : 4,
      surfaceTintColor: Colors.transparent,
      shadowColor: palette.navigationShadow.withValues(
        alpha: isDark ? 0.45 : 0.2,
      ),
      shape: Border(
        bottom: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: isDark ? 0.46 : 0.7),
        ),
      ),
      toolbarHeight: isDark ? 62 : 64,
      iconTheme: IconThemeData(color: palette.activeIcon, size: 22),
      actionsIconTheme: IconThemeData(color: palette.inactiveIcon, size: 22),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  static CardThemeData _buildCardTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return CardThemeData(
      color: palette.cardBackground,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      elevation: isDark ? 0 : 0.5,
      shadowColor: palette.actionShadow.withValues(alpha: isDark ? 0.4 : 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(palette.cardRadius),
        side: BorderSide(
          color: scheme.outlineVariant.withValues(alpha: isDark ? 0.7 : 0.82),
        ),
      ),
    );
  }

  static NavigationBarThemeData _buildNavigationBarTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      height: palette.navigationHeight,
      indicatorColor: palette.navigationIndicator.withValues(
        alpha: isDark ? 0.42 : 0.78,
      ),
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isDark ? 13 : 15),
      ),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? palette.activeIcon : palette.inactiveIcon,
          size: 24,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          color: selected ? scheme.primary : palette.passiveText,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          fontSize: 12,
          letterSpacing: selected ? 0.22 : 0.12,
        );
      }),
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    final borderRadius = BorderRadius.circular(palette.inputRadius);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: borderRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: palette.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      labelStyle: TextStyle(
        color: palette.passiveText,
        fontWeight: FontWeight.w500,
      ),
      hintStyle: TextStyle(color: palette.passiveText.withValues(alpha: 0.85)),
      helperStyle: TextStyle(color: palette.passiveText),
      prefixIconColor: palette.activeIcon,
      suffixIconColor: palette.inactiveIcon,
      enabledBorder: inputBorder(scheme.outlineVariant),
      disabledBorder: inputBorder(
        scheme.outlineVariant.withValues(alpha: 0.55),
      ),
      focusedBorder: inputBorder(scheme.primary, 1.5),
      errorBorder: inputBorder(scheme.error, 1.2),
      focusedErrorBorder: inputBorder(scheme.error, 1.5),
      border: inputBorder(scheme.outlineVariant),
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shadowColor: palette.actionShadow.withValues(
          alpha: isDark ? 0.55 : 0.18,
        ),
        elevation: isDark ? 2 : 1.2,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.buttonRadius),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.9)),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  static FilledButtonThemeData _buildFilledButtonTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        disabledBackgroundColor: scheme.surfaceContainerHighest,
        disabledForegroundColor: scheme.onSurfaceVariant,
        shadowColor: palette.actionShadow.withValues(
          alpha: isDark ? 0.44 : 0.18,
        ),
        elevation: isDark ? 0 : 0.6,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.buttonRadius),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        minimumSize: const Size(0, 52),
        side: BorderSide(color: scheme.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(palette.buttonRadius),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.18,
        ),
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme({
    required ColorScheme scheme,
  }) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }

  static SwitchThemeData _buildSwitchTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.onPrimary;
        }
        return palette.switchThumbOff;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return palette.switchTrackOff;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary.withValues(alpha: 0.32);
        }
        return scheme.outlineVariant;
      }),
    );
  }

  static SnackBarThemeData _buildSnackBarTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.snackBackground,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: palette.snackForeground,
        fontWeight: FontWeight.w600,
      ),
      actionTextColor: scheme.tertiary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }

  static DialogThemeData _buildDialogTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return DialogThemeData(
      backgroundColor: palette.dialogBackground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isDark ? 20 : 24),
      ),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w800,
      ),
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static BottomSheetThemeData _buildBottomSheetTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return BottomSheetThemeData(
      backgroundColor: palette.bottomSheetBackground,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: scheme.outline,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isDark ? 22 : 28),
        ),
      ),
    );
  }

  static CheckboxThemeData _buildCheckboxTheme({
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    return CheckboxThemeData(
      visualDensity: VisualDensity.compact,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: BorderSide(color: palette.checkboxBorder, width: 1.3),
      checkColor: WidgetStatePropertyAll(scheme.onPrimary),
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        if (states.contains(WidgetState.disabled)) {
          return scheme.surfaceContainerHighest;
        }
        return Colors.transparent;
      }),
    );
  }

  static ListTileThemeData _buildListTileTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
    required AppColorSystem palette,
  }) {
    return ListTileThemeData(
      iconColor: palette.activeIcon,
      textColor: scheme.onSurface,
      tileColor: Colors.transparent,
      selectedTileColor: scheme.primaryContainer.withValues(alpha: 0.28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titleTextStyle: textTheme.titleMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(
        color: palette.passiveText,
      ),
    );
  }

  static PopupMenuThemeData _buildPopupMenuTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
  }) {
    return PopupMenuThemeData(
      color: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      textStyle: textTheme.bodyMedium?.copyWith(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  static DatePickerThemeData _buildDatePickerTheme({
    required TextTheme textTheme,
    required ColorScheme scheme,
    required AppColorSystem palette,
    required bool isDark,
  }) {
    return DatePickerThemeData(
      backgroundColor: palette.dialogBackground,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isDark ? 20 : 24),
      ),
      headerBackgroundColor: scheme.primaryContainer,
      headerForegroundColor: scheme.onPrimaryContainer,
      dayStyle: textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.onPrimary;
        }
        return scheme.onSurface;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }
        return null;
      }),
      todayForegroundColor: WidgetStatePropertyAll(scheme.primary),
      todayBorder: BorderSide(color: scheme.primary, width: 1.2),
      dividerColor: scheme.outlineVariant,
    );
  }
}
