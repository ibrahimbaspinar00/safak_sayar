import 'package:flutter/material.dart';

import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.appState,
  });

  final AppStateService appState;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Veriler sifirlansin mi?'),
          content: const Text(
            'Profil bilgileri, notlar ve tema secimi silinecek. Bu islem geri alinmaz.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Evet, Sifirla'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await appState.resetAllData();

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Tum veriler sifirlandi.')));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
          children: [
            const PageHeader(
              title: 'Ayarlar',
              subtitle: 'Tema ve uygulama verilerini yonet.',
            ),
            const SizedBox(height: 18),
            PremiumCard(
              style: PremiumCardStyle.elevated,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.listRowBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      title: const Text('Koyu Tema'),
                      subtitle: const Text('Premium koyu gorunum modunu ac/kapat.'),
                      value: appState.isDarkMode,
                      onChanged: appState.toggleTheme,
                      secondary: const Icon(Icons.dark_mode_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(color: tokens.dividerStrong),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: tokens.listRowBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      leading: const Icon(Icons.refresh_rounded),
                      title: const Text('Tum Verileri Sifirla'),
                      subtitle: const Text('Profil, notlar ve tema secimleri temizlenir.'),
                      trailing: FilledButton.tonal(
                        onPressed: () => _confirmReset(context),
                        child: const Text('Sifirla'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Uygulama Bilgisi', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text('SafakSayar v1.0.0'),
                  const SizedBox(height: 4),
                  Text(
                    'Amac: Askerlik suresini duzenli ve motive sekilde takip etmek.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
