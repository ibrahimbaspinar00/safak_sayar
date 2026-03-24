import 'package:flutter/material.dart';

import '../models/countdown_stats.dart';
import '../theme/app_theme_tokens.dart';
import 'premium_card.dart';

class CountdownHeroCard extends StatelessWidget {
  const CountdownHeroCard({
    super.key,
    required this.stats,
  });

  final CountdownStats stats;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String title;
    String badge;

    if (stats.isDischarged) {
      title = 'TERHIS';
      badge = '+${stats.daysSinceDischarge} gun';
    } else if (stats.isBeforeDelivery) {
      title = '${stats.daysUntilDelivery}';
      badge = 'Teslime kalan';
    } else {
      title = '${stats.remainingDays}';
      badge = 'SAFAK';
    }

    return PremiumCard(
      padding: const EdgeInsets.all(22),
      style: PremiumCardStyle.elevated,
      backgroundGradient: tokens.heroBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: tokens.badgeBackground.withValues(alpha: isDark ? 0.78 : 0.28),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: tokens.badgeForeground.withValues(alpha: isDark ? 0.24 : 0.18),
                  ),
                ),
                child: Text(
                  badge,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.badgeForeground,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isDark ? 0.4 : 0.1,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '%${(stats.progress * 100).toStringAsFixed(1)}',
                style: textTheme.titleMedium?.copyWith(color: tokens.heroText),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: textTheme.headlineMedium?.copyWith(
              color: tokens.heroText,
              fontSize: isDark ? 60 : 54,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: isDark ? 0.7 : -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            stats.statusMessage,
            style: textTheme.bodyLarge?.copyWith(
              color: tokens.heroText.withValues(alpha: isDark ? 0.92 : 0.9),
              fontWeight: isDark ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: stats.progress),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: isDark ? 10 : 9,
                  backgroundColor: tokens.progressTrack.withValues(alpha: isDark ? 0.7 : 0.55),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    tokens.progressValue,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
