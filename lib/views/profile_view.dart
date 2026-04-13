import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../config/app_strings.dart';
import '../models/soldier_profile.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../utils/snackbar_helper.dart';
import '../utils/countdown_calculator.dart';
import 'auth_view.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.appState});

  final AppStateService appState;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _hometownController;
  late final TextEditingController _dutyCityController;
  late final TextEditingController _unitNameController;
  late final TextEditingController _shortNoteController;
  String? _lastSyncedProfileSignature;

  DateTime? _deliveryDate;
  DateTime? _dischargeDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController();
    _hometownController = TextEditingController();
    _dutyCityController = TextEditingController();
    _unitNameController = TextEditingController();
    _shortNoteController = TextEditingController();
    widget.appState.addListener(_handleAppStateChanged);
    _syncWithExternalProfile(force: true);
  }

  @override
  void didUpdateWidget(covariant ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.appState, widget.appState)) {
      oldWidget.appState.removeListener(_handleAppStateChanged);
      widget.appState.addListener(_handleAppStateChanged);
    }
    _syncWithExternalProfile();
  }

  @override
  void dispose() {
    widget.appState.removeListener(_handleAppStateChanged);
    _fullNameController.dispose();
    _hometownController.dispose();
    _dutyCityController.dispose();
    _unitNameController.dispose();
    _shortNoteController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return ProfileStrings.requiredField;
    }
    return null;
  }

  void _handleAppStateChanged() {
    if (!mounted) {
      return;
    }
    _syncWithExternalProfile();
  }

  void _syncWithExternalProfile({bool force = false}) {
    final currentProfile = widget.appState.profile;
    final currentSignature = _profileSignature(currentProfile);
    if (!force && currentSignature == _lastSyncedProfileSignature) {
      return;
    }

    setState(() {
      _applyProfileToForm(currentProfile);
    });
  }

  void _applyProfileToForm(SoldierProfile? profile) {
    _fullNameController.text = profile?.fullName ?? '';
    _hometownController.text = profile?.hometown ?? '';
    _dutyCityController.text = profile?.dutyCity ?? '';
    _unitNameController.text = profile?.unitName ?? '';
    _shortNoteController.text = profile?.shortNote ?? '';
    _deliveryDate = profile?.deliveryDate;
    _dischargeDate = profile?.dischargeDate;
    _lastSyncedProfileSignature = _profileSignature(profile);
  }

  String? _profileSignature(SoldierProfile? profile) {
    if (profile == null) {
      return null;
    }

    return [
      profile.fullName,
      profile.hometown,
      profile.dutyCity,
      profile.unitName,
      profile.shortNote,
      profile.deliveryDate.toIso8601String(),
      profile.dischargeDate.toIso8601String(),
    ].join('|');
  }

  Future<void> _pickDate({required bool isDelivery}) async {
    final now = DateTime.now();
    final initialDate = isDelivery
        ? (_deliveryDate ?? now)
        : (_dischargeDate ?? _deliveryDate ?? now);

    final firstDate = DateTime(now.year - 2);
    final lastDate = DateTime(now.year + 5);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: isDelivery
          ? ProfileStrings.pickDeliveryDateHelp
          : ProfileStrings.pickDischargeDateHelp,
      cancelText: ProfileStrings.dateCancel,
      confirmText: ProfileStrings.dateConfirm,
    );

    if (!mounted) {
      return;
    }
    if (picked == null) {
      return;
    }

    setState(() {
      if (isDelivery) {
        _deliveryDate = picked;
        if (_dischargeDate != null && _dischargeDate!.isBefore(picked)) {
          _dischargeDate = picked;
        }
      } else {
        _dischargeDate = picked;
      }
    });
  }

  Future<void> _saveProfile() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    if (_deliveryDate == null || _dischargeDate == null) {
      showAppSnackBar(context, ProfileStrings.missingDates);
      return;
    }

    if (_dischargeDate!.isBefore(_deliveryDate!)) {
      showAppSnackBar(context, ProfileStrings.invalidDateRange);
      return;
    }

    setState(() => _isSaving = true);

    final profile = SoldierProfile(
      fullName: _fullNameController.text.trim(),
      hometown: _hometownController.text.trim(),
      dutyCity: _dutyCityController.text.trim(),
      unitName: _unitNameController.text.trim(),
      deliveryDate: _deliveryDate!,
      dischargeDate: _dischargeDate!,
      shortNote: _shortNoteController.text.trim(),
    );

    final saved = await widget.appState.saveProfile(profile);

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);
    if (!saved) {
      showAppSnackBar(
        context,
        widget.appState.errorMessage ?? ProfileStrings.saveErrorFallback,
      );
      return;
    }

    showAppSnackBar(context, ProfileStrings.saveSuccess);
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

  Future<void> _deleteAccount() async {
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

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;
    final dateFormat = DateFormat('dd.MM.yyyy');
    final countdown = (_deliveryDate != null && _dischargeDate != null)
        ? CountdownCalculator.calculate(
            today: DateTime.now(),
            deliveryDate: _deliveryDate!,
            dischargeDate: _dischargeDate!,
          )
        : null;

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
            children: [
              const PageHeader(
                title: NavigationStrings.profile,
                subtitle: ProfileStrings.pageSubtitle,
              ),
              const SizedBox(height: 20),
              PremiumCard(
                style: PremiumCardStyle.elevated,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ProfileStrings.accountCardTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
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
                            widget.appState.isSignedIn
                                ? Icons.verified_user_rounded
                                : Icons.person_off_outlined,
                            color: widget.appState.isSignedIn
                                ? Theme.of(context).colorScheme.primary
                                : tokens.iconSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.appState.isSignedIn
                                      ? ProfileStrings.signedInLabel
                                      : ProfileStrings.signedOutLabel,
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  widget.appState.isSignedIn
                                      ? (widget.appState.userEmail ??
                                            (widget.appState.userDisplayName ??
                                                CommonStrings.unknown))
                                      : ProfileStrings.signedOutHint,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: tokens.mutedText,
                                  ),
                                ),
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
                            onPressed: widget.appState.isSignedIn
                                ? _signOut
                                : _openAuth,
                            child: Text(
                              widget.appState.isSignedIn
                                  ? SettingsStrings.signOutAction
                                  : ProfileStrings.openSignIn,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.appState.isSignedIn) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _deleteAccount,
                          icon: Icon(
                            Icons.delete_forever_rounded,
                            color: Theme.of(context).colorScheme.error,
                          ),
                          label: Text(
                            SettingsStrings.deleteAccountAction,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (countdown != null) ...[
                PremiumCard(
                  style: PremiumCardStyle.elevated,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FormSectionTitle(
                        title: ProfileStrings.calendarSummaryTitle,
                        subtitle: ProfileStrings.calendarSummarySubtitle,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _InfoValueTile(
                              label: HomeStrings.remainingDays,
                              value: countdown.remainingDays.toString(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _InfoValueTile(
                              label: HomeStrings.elapsedDays,
                              value: countdown.elapsedDays.toString(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _InfoValueTile(
                              label: HomeStrings.totalDays,
                              value: countdown.totalDays.toString(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              PremiumCard(
                style: PremiumCardStyle.elevated,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _FormSectionTitle(
                      title: ProfileStrings.personalInfoTitle,
                      subtitle: ProfileStrings.personalInfoSubtitle,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _fullNameController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: ProfileStrings.fullName,
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hometownController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: ProfileStrings.hometown,
                        prefixIcon: Icon(Icons.home_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _dutyCityController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: ProfileStrings.dutyCity,
                        prefixIcon: Icon(Icons.location_city_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _unitNameController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: ProfileStrings.unitName,
                        prefixIcon: Icon(Icons.apartment_rounded),
                      ),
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
                    const _FormSectionTitle(
                      title: ProfileStrings.militaryScheduleTitle,
                      subtitle: ProfileStrings.militaryScheduleSubtitle,
                    ),
                    const SizedBox(height: 12),
                    _DateInputField(
                      label: ProfileStrings.deliveryDate,
                      value: _deliveryDate == null
                          ? null
                          : dateFormat.format(_deliveryDate!),
                      onTap: () => _pickDate(isDelivery: true),
                      icon: Icons.event_available_rounded,
                    ),
                    const SizedBox(height: 12),
                    _DateInputField(
                      label: ProfileStrings.dischargeDate,
                      value: _dischargeDate == null
                          ? null
                          : dateFormat.format(_dischargeDate!),
                      onTap: () => _pickDate(isDelivery: false),
                      icon: Icons.flag_circle_rounded,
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
                    const _FormSectionTitle(
                      title: ProfileStrings.extraNoteTitle,
                      subtitle: ProfileStrings.extraNoteSubtitle,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _shortNoteController,
                      maxLines: 3,
                      minLines: 2,
                      decoration: const InputDecoration(
                        labelText: ProfileStrings.extraNoteLabel,
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(
                          _isSaving
                              ? ProfileStrings.savingButton
                              : ProfileStrings.saveButton,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateInputField extends StatelessWidget {
  const _DateInputField({
    required this.label,
    required this.value,
    required this.onTap,
    required this.icon,
  });

  final String label;
  final String? value;
  final VoidCallback onTap;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          suffixIcon: const Icon(Icons.calendar_month_rounded),
        ),
        child: Text(
          value ?? ProfileStrings.datePlaceholder,
          style: TextStyle(
            color: value == null
                ? tokens.mutedText
                : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle({required this.title, required this.subtitle});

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
            letterSpacing: 0.15,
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

class _InfoValueTile extends StatelessWidget {
  const _InfoValueTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.listRowBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
