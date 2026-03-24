import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';

enum PremiumCardStyle {
  base,
  elevated,
}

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

    final gradient =
        backgroundGradient ??
        (style == PremiumCardStyle.elevated
            ? tokens.elevatedCardBackground
            : tokens.cardBackground);

    final radius = BorderRadius.circular(tokens.cardRadius);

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
            color: tokens.cardShadow.withValues(alpha: 0.35),
            blurRadius: tokens.cardShadowBlur,
            offset: tokens.cardShadowOffset,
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
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: card,
      ),
    );
  }
}
