import 'package:flutter/material.dart';

import '../theme/app_theme_tokens.dart';
import 'premium_card.dart';

class ProfileEmptyState extends StatelessWidget {
  const ProfileEmptyState({
    super.key,
    required this.onGoToProfile,
  });

  final VoidCallback onGoToProfile;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return PremiumCard(
      style: PremiumCardStyle.elevated,
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tokens.badgeBackground,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: tokens.cardBorder),
            ),
            child: Icon(
              Icons.person_add_alt_1_rounded,
              size: 28,
              color: tokens.iconPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text('Hos geldin', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Safak hesabini baslatmak icin once bilgilerini gir. Sonrasinda tum sureci profesyonel bir panelden takip edebilirsin.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onGoToProfile,
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Bilgilerimi Gir'),
          ),
        ],
      ),
    );
  }
}
