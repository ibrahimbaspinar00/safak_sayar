import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';
import 'premium_card.dart';

class StatInfoCard extends StatelessWidget {
  const StatInfoCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PremiumCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: tokens.badgeBackground.withValues(
                alpha: isDark ? 0.42 : 0.78,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: tokens.cardBorder.withValues(
                  alpha: isDark ? 0.85 : 0.65,
                ),
              ),
            ),
            child: Icon(icon, size: 18, color: tokens.iconPrimary),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.25,
            ),
          ),
        ],
      ),
    );
  }
}
