import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_metadata.dart';
import '../config/app_strings.dart';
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
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        const PageHeader(
          title: AppMetadata.appName,
          subtitle: HomeStrings.emptyHeaderSubtitle,
        ),
        const SizedBox(height: 20),
        ProfileEmptyState(onGoToProfile: onNavigateToProfile),
        const SizedBox(height: 14),
        PremiumCard(
          style: PremiumCardStyle.elevated,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeading(
                title: HomeStrings.starterPlanTitle,
                subtitle: HomeStrings.starterPlanSubtitle,
              ),
              const SizedBox(height: 12),
              const _ChecklistItem(
                icon: Icons.person_add_alt_1_rounded,
                text: HomeStrings.checklistProfile,
              ),
              const SizedBox(height: 8),
              const _ChecklistItem(
                icon: Icons.event_available_rounded,
                text: HomeStrings.checklistDates,
              ),
              const SizedBox(height: 8),
              const _ChecklistItem(
                icon: Icons.sticky_note_2_rounded,
                text: HomeStrings.checklistFirstNote,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PremiumCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(HomeStrings.dailyMotivation, style: textTheme.titleMedium),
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
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('dd.MM.yyyy');

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
      children: [
        PageHeader(
          title: HomeStrings.dashboardTitle,
          subtitle:
              '${profile.fullName} ${HomeStrings.dashboardSubtitleSuffix}',
          trailing: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: tokens.badgeBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.cardBorder),
            ),
            child: Icon(Icons.shield_moon_rounded, color: tokens.iconPrimary),
          ),
        ),
        const SizedBox(height: 20),
        CountdownHeroCard(stats: stats),
        const SizedBox(height: 16),
        PremiumCard(
          style: PremiumCardStyle.elevated,
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeading(
                title: HomeStrings.quickStatsTitle,
                subtitle: HomeStrings.quickStatsSubtitle,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatInfoCard(
                      title: HomeStrings.remainingDays,
                      value: stats.remainingDays.toString(),
                      icon: Icons.hourglass_bottom_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatInfoCard(
                      title: HomeStrings.elapsedDays,
                      value: stats.elapsedDays.toString(),
                      icon: Icons.timelapse_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatInfoCard(
                      title: HomeStrings.totalDays,
                      value: stats.totalDays.toString(),
                      icon: Icons.date_range_rounded,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PremiumCard(
          style: PremiumCardStyle.elevated,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionHeading(
                title: HomeStrings.militaryInfoTitle,
                subtitle: HomeStrings.militaryInfoSubtitle,
              ),
              const SizedBox(height: 10),
              DetailRow(
                icon: Icons.event_available_rounded,
                label: HomeStrings.deliveryDate,
                value: dateFormat.format(profile.deliveryDate),
              ),
              DetailRow(
                icon: Icons.flag_circle_rounded,
                label: HomeStrings.dischargeDate,
                value: dateFormat.format(profile.dischargeDate),
              ),
              DetailRow(
                icon: Icons.location_city_rounded,
                label: HomeStrings.hometown,
                value: profile.hometown,
              ),
              DetailRow(
                icon: Icons.location_on_rounded,
                label: HomeStrings.dutyCity,
                value: profile.dutyCity,
              ),
              DetailRow(
                icon: Icons.apartment_rounded,
                label: HomeStrings.unitName,
                value: profile.unitName,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        PremiumCard(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(HomeStrings.dailyMotivation, style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(appState.dailyQuote),
            ],
          ),
        ),
        if (profile.shortNote.trim().isNotEmpty) ...[
          const SizedBox(height: 14),
          PremiumCard(
            style: PremiumCardStyle.elevated,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(HomeStrings.shortNoteTitle, style: textTheme.titleMedium),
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.listRowBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: tokens.iconPrimary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
