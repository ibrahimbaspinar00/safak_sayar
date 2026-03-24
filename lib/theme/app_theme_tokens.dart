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
        colors: [Color(0xFFF7FBF8), Color(0xFFEEF5F1), Color(0xFFE7F0EB)],
      ),
      cardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFFFFF), Color(0xFFF4FAF7)],
      ),
      elevatedCardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFCFFFD), Color(0xFFEFF7F3)],
      ),
      heroBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF447C6B), Color(0xFF2E5F50), Color(0xFF23483D)],
      ),
      navigationBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFFFFF), Color(0xFFF2F8F4)],
      ),
      navigationBorder: Color(0xFFCFE0D8),
      navigationShadow: Color(0xFF8FA9A0),
      headerTitle: Color(0xFF1D312A),
      headerSubtitle: Color(0xFF5A746A),
      cardBorder: Color(0xFFD7E5DF),
      cardShadow: Color(0xFFA1B7AF),
      iconPrimary: Color(0xFF2F6255),
      iconSecondary: Color(0xFF6E867D),
      mutedText: Color(0xFF6F827A),
      badgeBackground: Color(0xFFEAF4EF),
      badgeForeground: Color(0xFF21453A),
      progressTrack: Color(0xFFD6E5DF),
      progressValue: Color(0xFF2E6355),
      listRowBackground: Color(0xFFF5FBF8),
      dividerStrong: Color(0xFFD0DED8),
      snackBackground: Color(0xFF1F352E),
      snackForeground: Color(0xFFF4FBF8),
      heroText: Color(0xFFFFFFFF),
      cardRadius: 24,
      cardBorderWidth: 0.95,
      cardShadowBlur: 30,
      cardShadowOffset: Offset(0, 16),
      floatingNavigation: true,
      navigationElevation: 28,
      navigationRadius: BorderRadius.all(Radius.circular(28)),
    );
  }

  factory AppThemeTokens.dark() {
    return const AppThemeTokens(
      pageBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0B0F0D), Color(0xFF121916), Color(0xFF1A2320)],
      ),
      cardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1A2320), Color(0xFF121916)],
      ),
      elevatedCardBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF26312C), Color(0xFF171F1B)],
      ),
      heroBackground: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3B4A40), Color(0xFF273229), Color(0xFF1A221C)],
      ),
      navigationBackground: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF151D19), Color(0xFF0F1512)],
      ),
      navigationBorder: Color(0xFF2E3B35),
      navigationShadow: Color(0xFF050706),
      headerTitle: Color(0xFFE9F1EA),
      headerSubtitle: Color(0xFFACBBAF),
      cardBorder: Color(0xFF34423B),
      cardShadow: Color(0xFF040605),
      iconPrimary: Color(0xFFC5D9A9),
      iconSecondary: Color(0xFF93A296),
      mutedText: Color(0xFF97A69D),
      badgeBackground: Color(0xFF253229),
      badgeForeground: Color(0xFFE7F0DD),
      progressTrack: Color(0xFF3A4942),
      progressValue: Color(0xFFC5D9A9),
      listRowBackground: Color(0xFF1A2420),
      dividerStrong: Color(0xFF2B3832),
      snackBackground: Color(0xFF27352D),
      snackForeground: Color(0xFFEAF2EC),
      heroText: Color(0xFFF0F6E8),
      cardRadius: 16,
      cardBorderWidth: 1.2,
      cardShadowBlur: 12,
      cardShadowOffset: Offset(0, 8),
      floatingNavigation: false,
      navigationElevation: 10,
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
      elevatedCardBackground:
          Gradient.lerp(elevatedCardBackground, other.elevatedCardBackground, t)!,
      heroBackground: Gradient.lerp(heroBackground, other.heroBackground, t)!,
      navigationBackground:
          Gradient.lerp(navigationBackground, other.navigationBackground, t)!,
      navigationBorder: Color.lerp(navigationBorder, other.navigationBorder, t)!,
      navigationShadow: Color.lerp(navigationShadow, other.navigationShadow, t)!,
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
      listRowBackground:
          Color.lerp(listRowBackground, other.listRowBackground, t)!,
      dividerStrong: Color.lerp(dividerStrong, other.dividerStrong, t)!,
      snackBackground: Color.lerp(snackBackground, other.snackBackground, t)!,
      snackForeground: Color.lerp(snackForeground, other.snackForeground, t)!,
      heroText: Color.lerp(heroText, other.heroText, t)!,
      cardRadius: lerpDouble(cardRadius, other.cardRadius, t)!,
      cardBorderWidth: lerpDouble(cardBorderWidth, other.cardBorderWidth, t)!,
      cardShadowBlur: lerpDouble(cardShadowBlur, other.cardShadowBlur, t)!,
      cardShadowOffset: Offset.lerp(cardShadowOffset, other.cardShadowOffset, t)!,
      floatingNavigation: t < 0.5 ? floatingNavigation : other.floatingNavigation,
      navigationElevation:
          lerpDouble(navigationElevation, other.navigationElevation, t)!,
      navigationRadius:
          BorderRadius.lerp(navigationRadius, other.navigationRadius, t)!,
    );
  }
}

extension AppThemeTokensContext on BuildContext {
  AppThemeTokens get appTokens => Theme.of(this).extension<AppThemeTokens>()!;
}
