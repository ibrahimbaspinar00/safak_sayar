import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_links.dart';
import '../config/app_metadata.dart';
import '../config/app_strings.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../theme/theme_controller.dart';
import '../utils/snackbar_helper.dart';
import 'auth_view.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key, required this.appState});

  final AppStateService appState;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String? _versionLabel;

  @override
  void initState() {
    super.initState();
    _loadVersionLabel();
  }

  Future<void> _loadVersionLabel() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      if (!mounted) {
        return;
      }

      setState(() {
        _versionLabel =
            '${SettingsStrings.versionPrefix} ${packageInfo.version} (${packageInfo.buildNumber})';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _versionLabel = CommonStrings.unknown);
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final changed = await widget.appState.setThemeMode(mode);
    if (!mounted || changed) {
      return;
    }

    showAppSnackBar(
      context,
      widget.appState.errorMessage ?? SettingsStrings.themeSaveError,
    );
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(SettingsStrings.resetDialogTitle),
          content: const Text(SettingsStrings.resetDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(CommonStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(SettingsStrings.resetDialogConfirm),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final resetDone = await widget.appState.resetAllData();
    if (!mounted) {
      return;
    }

    if (!resetDone) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ?? SettingsStrings.resetErrorFallback,
      );
      return;
    }

    showAppSnackBar(context, SettingsStrings.resetSuccess);
  }

  Future<void> _openAuth() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthView(appState: widget.appState),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _signOut() async {
    final success = await widget.appState.signOutUser();
    if (!mounted) {
      return;
    }

    if (!success) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ?? 'Çıkış yapılamadı.',
      );
      return;
    }

    showAppSnackBar(context, 'Çıkış yapıldı.');
    setState(() {});
  }

  Future<void> _loadSampleUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(SettingsStrings.demoDialogTitle),
          content: const Text(SettingsStrings.demoDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(CommonStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(SettingsStrings.demoAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final loaded = await widget.appState.loadSampleUser();
    if (!mounted) {
      return;
    }

    if (!loaded) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ?? SettingsStrings.demoErrorFallback,
      );
      return;
    }

    showAppSnackBar(context, SettingsStrings.demoSuccess);
  }

  Future<void> _deleteAccount() async {
    if (!widget.appState.isSignedIn) {
      showAppSnackBar(context, SettingsStrings.accountSubtitleSignedOut);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(SettingsStrings.deleteAccountDialogTitle),
          content: const Text(SettingsStrings.deleteAccountDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(CommonStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(SettingsStrings.deleteAccountDialogConfirm),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    final deleted = await widget.appState.deleteAccount();
    if (!mounted) {
      return;
    }

    if (!deleted) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ??
            SettingsStrings.deleteAccountErrorFallback,
      );
      return;
    }

    final warning = widget.appState.errorMessage;
    if (warning != null && warning.isNotEmpty) {
      showAppSnackBar(
        context,
        '${SettingsStrings.deleteAccountSuccess} $warning',
      );
      widget.appState.clearError(notify: false);
    } else {
      showAppSnackBar(context, SettingsStrings.deleteAccountSuccess);
    }
    setState(() {});
  }

  Future<void> _openPrivacyPolicy() async {
    final uri = Uri.tryParse(AppLinks.privacyPolicyUrl);
    if (uri == null) {
      showAppSnackBar(context, SettingsStrings.privacyPolicyOpenError);
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!mounted || opened) {
        return;
      }
      showAppSnackBar(context, SettingsStrings.privacyPolicyOpenError);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, SettingsStrings.privacyPolicyOpenError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final dataSectionSubtitle = kReleaseMode
        ? SettingsStrings.dataOpsSubtitleRelease
        : SettingsStrings.dataOpsSubtitle;
    final cloudSyncState = widget.appState.cloudSyncStatus;
    final cloudSyncDetail = widget.appState.cloudSyncStatusDetail;
    final cloudSyncUserId = widget.appState.cloudUserId;
    final lastCloudSyncAt = widget.appState.lastCloudSyncAt;
    final cloudSyncStatus = switch (cloudSyncState) {
      CloudSyncStatus.localOnly => SettingsStrings.cloudSyncInactive,
      CloudSyncStatus.connecting => SettingsStrings.cloudSyncConnecting,
      CloudSyncStatus.connected => SettingsStrings.cloudSyncConnected,
      CloudSyncStatus.synced => SettingsStrings.cloudSyncSynced,
      CloudSyncStatus.error => SettingsStrings.cloudSyncError,
    };
    final cloudIcon = switch (cloudSyncState) {
      CloudSyncStatus.localOnly => Icons.cloud_off_rounded,
      CloudSyncStatus.connecting => Icons.cloud_sync_rounded,
      CloudSyncStatus.connected => Icons.cloud_queue_rounded,
      CloudSyncStatus.synced => Icons.cloud_done_rounded,
      CloudSyncStatus.error => Icons.cloud_off_rounded,
    };
    final cloudIconColor = switch (cloudSyncState) {
      CloudSyncStatus.localOnly => tokens.iconSecondary,
      CloudSyncStatus.connecting => Theme.of(context).colorScheme.primary,
      CloudSyncStatus.connected => Theme.of(context).colorScheme.primary,
      CloudSyncStatus.synced => Theme.of(context).colorScheme.primary,
      CloudSyncStatus.error => Theme.of(context).colorScheme.error,
    };
    final cloudStatusColor = cloudSyncState == CloudSyncStatus.error
        ? Theme.of(context).colorScheme.error
        : tokens.mutedText;
    final lastSyncLabel = lastCloudSyncAt == null
        ? null
        : '${SettingsStrings.cloudSyncLastSyncPrefix}: '
              '${DateFormat('dd.MM.yyyy HH:mm').format(lastCloudSyncAt)}';
    final isSignedIn = widget.appState.isSignedIn;
    final userName = widget.appState.userDisplayName ?? CommonStrings.unknown;
    final userEmail = widget.appState.userEmail;

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: [
            const PageHeader(
              title: NavigationStrings.settings,
              subtitle: SettingsStrings.pageSubtitle,
            ),
            const SizedBox(height: 20),
            PremiumCard(
              style: PremiumCardStyle.elevated,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsSectionHeader(
                    title: SettingsStrings.appearanceTitle,
                    subtitle: SettingsStrings.appearanceSubtitle,
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < ThemeController.options.length; i++) ...[
                    _ThemeOptionTile(
                      option: ThemeController.options[i],
                      selected:
                          widget.appState.themeMode ==
                          ThemeController.options[i].mode,
                      onTap: () =>
                          _setThemeMode(ThemeController.options[i].mode),
                    ),
                    if (i != ThemeController.options.length - 1)
                      const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              style: PremiumCardStyle.elevated,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsSectionHeader(
                    title: SettingsStrings.dataOpsTitle,
                    subtitle: dataSectionSubtitle,
                  ),
                  const SizedBox(height: 12),
                  if (!kReleaseMode) ...[
                    _ActionTile(
                      icon: Icons.person_search_rounded,
                      title: SettingsStrings.demoTitle,
                      subtitle: SettingsStrings.demoSubtitle,
                      actionLabel: SettingsStrings.demoAction,
                      onPressed: _loadSampleUser,
                    ),
                    const SizedBox(height: 10),
                    Divider(color: tokens.dividerStrong),
                    const SizedBox(height: 10),
                  ],
                  _ActionTile(
                    icon: Icons.refresh_rounded,
                    title: SettingsStrings.resetTitle,
                    subtitle: SettingsStrings.resetSubtitle,
                    actionLabel: SettingsStrings.resetAction,
                    isDestructive: true,
                    onPressed: _confirmReset,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              style: PremiumCardStyle.elevated,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsSectionHeader(
                    title: SettingsStrings.accountTitle,
                    subtitle: isSignedIn
                        ? SettingsStrings.accountSubtitleSignedIn
                        : SettingsStrings.accountSubtitleSignedOut,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: tokens.listRowBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSignedIn
                              ? Icons.verified_user_rounded
                              : Icons.person_outline_rounded,
                          color: isSignedIn
                              ? Theme.of(context).colorScheme.primary
                              : tokens.iconSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isSignedIn
                                    ? userName
                                    : ProfileStrings.signedOutLabel,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (userEmail != null &&
                                  userEmail.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  userEmail,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.mutedText,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 2),
                              Text(
                                widget.appState.authMethodLabel,
                                style: textTheme.bodySmall?.copyWith(
                                  color: tokens.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton.tonal(
                          onPressed: isSignedIn ? _signOut : _openAuth,
                          child: Text(
                            isSignedIn
                                ? SettingsStrings.signOutAction
                                : SettingsStrings.signInAction,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSignedIn) ...[
                    const SizedBox(height: 10),
                    _ActionTile(
                      icon: Icons.delete_forever_rounded,
                      title: SettingsStrings.deleteAccountTitle,
                      subtitle: SettingsStrings.deleteAccountSubtitle,
                      actionLabel: SettingsStrings.deleteAccountAction,
                      onPressed: _deleteAccount,
                      isDestructive: true,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              style: PremiumCardStyle.elevated,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SettingsSectionHeader(
                    title: SettingsStrings.legalTitle,
                    subtitle: SettingsStrings.privacyPolicySubtitle,
                  ),
                  const SizedBox(height: 12),
                  _ActionTile(
                    icon: Icons.privacy_tip_outlined,
                    title: SettingsStrings.privacyPolicyTitle,
                    subtitle: AppLinks.privacyPolicyUrl,
                    actionLabel: SettingsStrings.privacyPolicyAction,
                    onPressed: _openPrivacyPolicy,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            PremiumCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    SettingsStrings.appInfoTitle,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${AppMetadata.appName} ${_versionLabel ?? CommonStrings.unknown}',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(AppMetadata.appPurpose, style: textTheme.bodyMedium),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.listRowBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: tokens.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(cloudIcon, color: cloudIconColor),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                SettingsStrings.cloudSyncTitle,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                cloudSyncStatus,
                                style: textTheme.bodySmall?.copyWith(
                                  color: cloudStatusColor,
                                ),
                              ),
                              if (cloudSyncDetail != null &&
                                  cloudSyncDetail.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  cloudSyncDetail,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.mutedText,
                                  ),
                                ),
                              ],
                              if (cloudSyncUserId != null &&
                                  cloudSyncUserId.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${SettingsStrings.cloudSyncUserPrefix}: '
                                  '${cloudSyncUserId.substring(0, cloudSyncUserId.length > 12 ? 12 : cloudSyncUserId.length)}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.mutedText,
                                  ),
                                ),
                              ],
                              if (lastSyncLabel != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  lastSyncLabel,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.mutedText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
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

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({required this.title, required this.subtitle});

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
            letterSpacing: 0.12,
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

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final ThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.72)
              : tokens.listRowBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? scheme.primary : tokens.cardBorder,
            width: selected ? 1.25 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              option.icon,
              color: selected ? scheme.primary : tokens.iconSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.title,
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedScale(
              scale: selected ? 1 : 0.9,
              duration: const Duration(milliseconds: 180),
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? scheme.primary : tokens.iconSecondary,
                size: 21,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onPressed,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String actionLabel;
  final Future<void> Function() onPressed;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final accentColor = isDestructive ? scheme.error : tokens.iconPrimary;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: tokens.listRowBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(color: tokens.mutedText),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton.tonal(
            onPressed: () => onPressed(),
            style: FilledButton.styleFrom(foregroundColor: accentColor),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }
}
