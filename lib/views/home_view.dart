import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/soldier_profile.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/countdown_calculator.dart';
import '../widgets/countdown_hero_card.dart';
import '../widgets/detail_row.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';
import '../widgets/profile_empty_state.dart';
import '../widgets/stat_info_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    required this.appState,
    required this.onNavigateToProfile,
  });

  final AppStateService appState;
  final VoidCallback onNavigateToProfile;

  @override
  Widget build(BuildContext context) {
    final profile = appState.profile;
    final tokens = context.appTokens;

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: profile == null
            ? _buildEmptyState(context)
            : _buildDashboard(context, profile),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
      children: [
        const PageHeader(
          title: 'SafakSayar',
          subtitle: 'Hazirsan bilgilerini ekleyip sayaci baslatalim.',
        ),
        const SizedBox(height: 24),
        ProfileEmptyState(onGoToProfile: onNavigateToProfile),
        const SizedBox(height: 16),
        PremiumCard(
          style: PremiumCardStyle.elevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Gunluk motivasyon',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(appState.dailyQuote),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboard(BuildContext context, SoldierProfile profile) {
    final stats = CountdownCalculator.calculate(
      today: DateTime.now(),
      deliveryDate: profile.deliveryDate,
      dischargeDate: profile.dischargeDate,
    );

    final tokens = context.appTokens;
    final dateFormat = DateFormat('dd.MM.yyyy');

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
      children: [
        PageHeader(
          title: 'Safak Paneli',
          subtitle: '${profile.fullName} icin guncel durum',
          trailing: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tokens.badgeBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.cardBorder),
            ),
            child: Icon(
              Icons.shield_moon_rounded,
              color: tokens.iconPrimary,
            ),
          ),
        ),
        const SizedBox(height: 18),
        CountdownHeroCard(stats: stats),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: StatInfoCard(
                title: 'Kalan Gun',
                value: stats.remainingDays.toString(),
                icon: Icons.hourglass_bottom_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatInfoCard(
                title: 'Gecen Gun',
                value: stats.elapsedDays.toString(),
                icon: Icons.timelapse_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatInfoCard(
                title: 'Toplam',
                value: stats.totalDays.toString(),
                icon: Icons.date_range_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        PremiumCard(
          style: PremiumCardStyle.elevated,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Askerlik Bilgileri', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              DetailRow(
                icon: Icons.event_available_rounded,
                label: 'Teslim Tarihi',
                value: dateFormat.format(profile.deliveryDate),
              ),
              DetailRow(
                icon: Icons.flag_circle_rounded,
                label: 'Terhis Tarihi',
                value: dateFormat.format(profile.dischargeDate),
              ),
              DetailRow(
                icon: Icons.location_city_rounded,
                label: 'Memleket',
                value: profile.hometown,
              ),
              DetailRow(
                icon: Icons.location_on_rounded,
                label: 'Askerlik Sehri',
                value: profile.dutyCity,
              ),
              DetailRow(
                icon: Icons.apartment_rounded,
                label: 'Birlik Adi',
                value: profile.unitName,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gunluk motivasyon', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(appState.dailyQuote),
            ],
          ),
        ),
        if (profile.shortNote.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          PremiumCard(
            style: PremiumCardStyle.elevated,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kisa Notun', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(profile.shortNote),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
