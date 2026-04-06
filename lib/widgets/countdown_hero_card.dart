import 'package:flutter/material.dart';

import '../config/app_strings.dart';
import '../models/countdown_stats.dart';
import '../theme/app_theme_tokens.dart';
import 'premium_card.dart';

class CountdownHeroCard extends StatelessWidget {
  const CountdownHeroCard({super.key, required this.stats});

  final CountdownStats stats;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final heroPrimaryText = isDark ? tokens.heroText : const Color(0xFF173A6C);
    final heroSecondaryText = isDark
        ? tokens.heroText.withValues(alpha: 0.9)
        : const Color(0xFF2A4E7F);

    String title;
    String badge;

    if (stats.isDischarged) {
      title = CountdownStrings.dischargedTitle;
      badge =
          '+${stats.daysSinceDischarge}${CountdownStrings.daysSinceDischargeSuffix}';
    } else if (stats.isBeforeDelivery) {
      title = '${stats.daysUntilDelivery}';
      badge = CountdownStrings.untilDelivery;
    } else {
      title = '${stats.remainingDays}';
      badge = CountdownStrings.safak;
    }

    return PremiumCard(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      style: PremiumCardStyle.elevated,
      backgroundGradient: tokens.heroBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tokens.badgeBackground.withValues(
                    alpha: isDark ? 0.62 : 0.26,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: tokens.badgeForeground.withValues(
                      alpha: isDark ? 0.34 : 0.2,
                    ),
                  ),
                ),
                child: Text(
                  badge,
                  style: textTheme.bodySmall?.copyWith(
                    color: isDark ? tokens.badgeForeground : scheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: isDark ? 0.4 : 0.1,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '%${(stats.progress * 100).toStringAsFixed(1)}',
                style: textTheme.titleMedium?.copyWith(
                  color: heroPrimaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            CountdownStrings.currentCounter,
            style: textTheme.bodySmall?.copyWith(
              color: heroSecondaryText,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: textTheme.headlineMedium?.copyWith(
              color: heroPrimaryText,
              fontSize: isDark ? 62 : 58,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: isDark ? 0.7 : -0.3,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            stats.statusMessage,
            style: textTheme.bodyLarge?.copyWith(
              color: heroSecondaryText,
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
                  backgroundColor: tokens.progressTrack.withValues(
                    alpha: isDark ? 0.7 : 0.55,
                  ),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    tokens.progressValue,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: CountdownStrings.elapsed,
                  value: stats.elapsedDays.toString(),
                  textColor: heroPrimaryText,
                  subTextColor: heroSecondaryText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMetric(
                  label: CountdownStrings.remaining,
                  value: stats.remainingDays.toString(),
                  textColor: heroPrimaryText,
                  subTextColor: heroSecondaryText,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _HeroMetric(
                  label: CountdownStrings.total,
                  value: stats.totalDays.toString(),
                  textColor: heroPrimaryText,
                  subTextColor: heroSecondaryText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.textColor,
    required this.subTextColor,
  });

  final String label;
  final String value;
  final Color textColor;
  final Color subTextColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.badgeBackground.withValues(alpha: isDark ? 0.32 : 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: textColor.withValues(alpha: isDark ? 0.18 : 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: subTextColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.22,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
