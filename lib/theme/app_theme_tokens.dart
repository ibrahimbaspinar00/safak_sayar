import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.pageBackground,
    required this.cardBackground,
    required this.elevatedCardBackground,
    required this.heroBackground,
    required this.navigationBackground,
    required this.navigationBorder,
    required this.navigationShadow,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.cardBorder,
    required this.cardShadow,
    required this.iconPrimary,
    required this.iconSecondary,
    required this.mutedText,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.progressTrack,
    required this.progressValue,
    required this.listRowBackground,
    required this.dividerStrong,
    required this.snackBackground,
    required this.snackForeground,
    required this.heroText,
    required this.cardRadius,
    required this.cardBorderWidth,
    required this.cardShadowBlur,
    required this.cardShadowOffset,
    required this.floatingNavigation,
    required this.navigationElevation,
    required this.navigationRadius,
  });

  final Gradient pageBackground;
  final Gradient cardBackground;
  final Gradient elevatedCardBackground;
  final Gradient heroBackground;
  final Gradient navigationBackground;

  final Color navigationBorder;
  final Color navigationShadow;
  final Color headerTitle;
  final Color headerSubtitle;
  final Color cardBorder;
  final Color cardShadow;
  final Color iconPrimary;
  final Color iconSecondary;
  final Color mutedText;
  final Color badgeBackground;
  final Color badgeForeground;
  final Color progressTrack;
  final Color progressValue;
  final Color listRowBackground;
  final Color dividerStrong;
  final Color snackBackground;
  final Color snackForeground;
  final Color heroText;

  final double cardRadius;
  final double cardBorderWidth;
  final double cardShadowBlur;
  final Offset cardShadowOffset;
  final bool floatingNavigation;
  final double navigationElevation;
  final BorderRadius navigationRadius;

  factory AppThemeTokens.light() {
    return const AppThemeTokens(
      pageBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF8FBFF), Color(0xFFF2F7FF), Color(0xFFE8F0FB)],
      ),
      cardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFF4F8FF)],
      ),
      elevatedCardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFEDF4FF)],
      ),
      heroBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFD9E8FF), Color(0xFFC2DAFF), Color(0xFFAACBFA)],
      ),
      navigationBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFDFEFF), Color(0xFFF1F6FF)],
      ),
      navigationBorder: Color(0xFFC8D9EF),
      navigationShadow: Color(0xFF7D96BB),
      headerTitle: Color(0xFF0F1E34),
      headerSubtitle: Color(0xFF5B7090),
      cardBorder: Color(0xFFD2DEEF),
      cardShadow: Color(0xFF8FA8CB),
      iconPrimary: Color(0xFF245BBE),
      iconSecondary: Color(0xFF5D7599),
      mutedText: Color(0xFF697E9A),
      badgeBackground: Color(0xFFE5EEFF),
      badgeForeground: Color(0xFF1D4B98),
      progressTrack: Color(0xFFD2E0F4),
      progressValue: Color(0xFF2F69CC),
      listRowBackground: Color(0xFFF3F8FF),
      dividerStrong: Color(0xFFD0DDEF),
      snackBackground: Color(0xFF1F2E45),
      snackForeground: Color(0xFFF3F7FF),
      heroText: Color(0xFFFFFFFF),
      cardRadius: 22,
      cardBorderWidth: 1.05,
      cardShadowBlur: 24,
      cardShadowOffset: Offset(0, 12),
      floatingNavigation: true,
      navigationElevation: 20,
      navigationRadius: BorderRadius.all(Radius.circular(24)),
    );
  }

  factory AppThemeTokens.dark() {
    return const AppThemeTokens(
      pageBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B1019), Color(0xFF101726), Color(0xFF141D2D)],
      ),
      cardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF182131), Color(0xFF121A28)],
      ),
      elevatedCardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF212D40), Color(0xFF162031)],
      ),
      heroBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2A4E86), Color(0xFF1C3358), Color(0xFF162742)],
      ),
      navigationBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF151F31), Color(0xFF10192A)],
      ),
      navigationBorder: Color(0xFF2F3E57),
      navigationShadow: Color(0xFF04070F),
      headerTitle: Color(0xFFEAF0FC),
      headerSubtitle: Color(0xFFA9B8CC),
      cardBorder: Color(0xFF314159),
      cardShadow: Color(0xFF02060E),
      iconPrimary: Color(0xFF8AB8FF),
      iconSecondary: Color(0xFF9CB0CE),
      mutedText: Color(0xFFA8B8CC),
      badgeBackground: Color(0xFF223650),
      badgeForeground: Color(0xFFD2E3FF),
      progressTrack: Color(0xFF304056),
      progressValue: Color(0xFF8AB8FF),
      listRowBackground: Color(0xFF1A2738),
      dividerStrong: Color(0xFF2F3D54),
      snackBackground: Color(0xFF27364E),
      snackForeground: Color(0xFFEAF0FC),
      heroText: Color(0xFFF3F7FF),
      cardRadius: 18,
      cardBorderWidth: 1.1,
      cardShadowBlur: 16,
      cardShadowOffset: Offset(0, 8),
      floatingNavigation: false,
      navigationElevation: 13,
      navigationRadius: BorderRadius.zero,
    );
  }

  @override
  AppThemeTokens copyWith({
    Gradient? pageBackground,
    Gradient? cardBackground,
    Gradient? elevatedCardBackground,
    Gradient? heroBackground,
    Gradient? navigationBackground,
    Color? navigationBorder,
    Color? navigationShadow,
    Color? headerTitle,
    Color? headerSubtitle,
    Color? cardBorder,
    Color? cardShadow,
    Color? iconPrimary,
    Color? iconSecondary,
    Color? mutedText,
    Color? badgeBackground,
    Color? badgeForeground,
    Color? progressTrack,
    Color? progressValue,
    Color? listRowBackground,
    Color? dividerStrong,
    Color? snackBackground,
    Color? snackForeground,
    Color? heroText,
    double? cardRadius,
    double? cardBorderWidth,
    double? cardShadowBlur,
    Offset? cardShadowOffset,
    bool? floatingNavigation,
    double? navigationElevation,
    BorderRadius? navigationRadius,
  }) {
    return AppThemeTokens(
      pageBackground: pageBackground ?? this.pageBackground,
      cardBackground: cardBackground ?? this.cardBackground,
      elevatedCardBackground:
          elevatedCardBackground ?? this.elevatedCardBackground,
      heroBackground: heroBackground ?? this.heroBackground,
      navigationBackground: navigationBackground ?? this.navigationBackground,
      navigationBorder: navigationBorder ?? this.navigationBorder,
      navigationShadow: navigationShadow ?? this.navigationShadow,
      headerTitle: headerTitle ?? this.headerTitle,
      headerSubtitle: headerSubtitle ?? this.headerSubtitle,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      iconPrimary: iconPrimary ?? this.iconPrimary,
      iconSecondary: iconSecondary ?? this.iconSecondary,
      mutedText: mutedText ?? this.mutedText,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      badgeForeground: badgeForeground ?? this.badgeForeground,
      progressTrack: progressTrack ?? this.progressTrack,
      progressValue: progressValue ?? this.progressValue,
      listRowBackground: listRowBackground ?? this.listRowBackground,
      dividerStrong: dividerStrong ?? this.dividerStrong,
      snackBackground: snackBackground ?? this.snackBackground,
      snackForeground: snackForeground ?? this.snackForeground,
      heroText: heroText ?? this.heroText,
      cardRadius: cardRadius ?? this.cardRadius,
      cardBorderWidth: cardBorderWidth ?? this.cardBorderWidth,
      cardShadowBlur: cardShadowBlur ?? this.cardShadowBlur,
      cardShadowOffset: cardShadowOffset ?? this.cardShadowOffset,
      floatingNavigation: floatingNavigation ?? this.floatingNavigation,
      navigationElevation: navigationElevation ?? this.navigationElevation,
      navigationRadius: navigationRadius ?? this.navigationRadius,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) {
      return this;
    }

    return AppThemeTokens(
      pageBackground: Gradient.lerp(pageBackground, other.pageBackground, t)!,
      cardBackground: Gradient.lerp(cardBackground, other.cardBackground, t)!,
      elevatedCardBackground: Gradient.lerp(
        elevatedCardBackground,
        other.elevatedCardBackground,
        t,
      )!,
      heroBackground: Gradient.lerp(heroBackground, other.heroBackground, t)!,
      navigationBackground: Gradient.lerp(
        navigationBackground,
        other.navigationBackground,
        t,
      )!,
      navigationBorder: Color.lerp(
        navigationBorder,
        other.navigationBorder,
        t,
      )!,
      navigationShadow: Color.lerp(
        navigationShadow,
        other.navigationShadow,
        t,
      )!,
      headerTitle: Color.lerp(headerTitle, other.headerTitle, t)!,
      headerSubtitle: Color.lerp(headerSubtitle, other.headerSubtitle, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      iconPrimary: Color.lerp(iconPrimary, other.iconPrimary, t)!,
      iconSecondary: Color.lerp(iconSecondary, other.iconSecondary, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      badgeForeground: Color.lerp(badgeForeground, other.badgeForeground, t)!,
      progressTrack: Color.lerp(progressTrack, other.progressTrack, t)!,
      progressValue: Color.lerp(progressValue, other.progressValue, t)!,
      listRowBackground: Color.lerp(
        listRowBackground,
        other.listRowBackground,
        t,
      )!,
      dividerStrong: Color.lerp(dividerStrong, other.dividerStrong, t)!,
      snackBackground: Color.lerp(snackBackground, other.snackBackground, t)!,
      snackForeground: Color.lerp(snackForeground, other.snackForeground, t)!,
      heroText: Color.lerp(heroText, other.heroText, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      cardBorderWidth: lerpDouble(cardBorderWidth, other.cardBorderWidth, t)!,
      cardShadowBlur: lerpDouble(cardShadowBlur, other.cardShadowBlur, t)!,
      cardShadowOffset: Offset.lerp(
        cardShadowOffset,
        other.cardShadowOffset,
        t,
      )!,
      floatingNavigation: t < 0.5
          ? floatingNavigation
          : other.floatingNavigation,
      navigationElevation: lerpDouble(
        navigationElevation,
        other.navigationElevation,
        t,
      )!,
      navigationRadius: BorderRadius.lerp(
        navigationRadius,
        other.navigationRadius,
        t,
      )!,
    );
  }
}

extension AppThemeTokensContext on BuildContext {
  AppThemeTokens get appTokens => Theme.of(this).extension<AppThemeTokens>()!;
}
