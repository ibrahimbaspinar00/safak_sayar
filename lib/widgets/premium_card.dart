import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

enum PremiumCardStyle { base, elevated }

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.style = PremiumCardStyle.base,
    this.backgroundGradient,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final PremiumCardStyle style;
  final Gradient? backgroundGradient;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final gradient =
        backgroundGradient ??
        (style == PremiumCardStyle.elevated
            ? tokens.elevatedCardBackground
            : tokens.cardBackground);

    final radiusValue = style == PremiumCardStyle.elevated
        ? tokens.cardRadius
        : (tokens.cardRadius - 2).clamp(12.0, tokens.cardRadius).toDouble();
    final radius = BorderRadius.circular(radiusValue);

    final shadowAlpha = isDark
        ? (style == PremiumCardStyle.elevated ? 0.58 : 0.42)
        : (style == PremiumCardStyle.elevated ? 0.24 : 0.16);
    final shadowBlur = style == PremiumCardStyle.elevated
        ? tokens.cardShadowBlur
        : tokens.cardShadowBlur * 0.72;
    final shadowOffset = style == PremiumCardStyle.elevated
        ? tokens.cardShadowOffset
        : Offset(tokens.cardShadowOffset.dx, tokens.cardShadowOffset.dy * 0.58);

    final card = Ink(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: gradient,
        border: Border.all(
          color: tokens.cardBorder,
          width: tokens.cardBorderWidth,
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.cardShadow.withValues(alpha: shadowAlpha),
            blurRadius: shadowBlur,
            offset: shadowOffset,
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: isDark ? 0.02 : 0.5),
            blurRadius: isDark ? 0 : 14,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return card;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: radius, child: card),
    );
  }
}
