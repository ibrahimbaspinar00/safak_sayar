import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/soldier_profile.dart';
import '../services/app_state_service.dart';
import '../theme/app_theme_tokens.dart';
import '../widgets/page_header.dart';
import '../widgets/premium_card.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    required this.appState,
  });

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

  DateTime? _deliveryDate;
  DateTime? _dischargeDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.appState.profile;

    _fullNameController = TextEditingController(text: profile?.fullName ?? '');
    _hometownController = TextEditingController(text: profile?.hometown ?? '');
    _dutyCityController = TextEditingController(text: profile?.dutyCity ?? '');
    _unitNameController = TextEditingController(text: profile?.unitName ?? '');
    _shortNoteController = TextEditingController(text: profile?.shortNote ?? '');

    _deliveryDate = profile?.deliveryDate;
    _dischargeDate = profile?.dischargeDate;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _hometownController.dispose();
    _dutyCityController.dispose();
    _unitNameController.dispose();
    _shortNoteController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bu alan bos birakilamaz.';
    }
    return null;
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
      helpText: isDelivery ? 'Teslim Tarihi Sec' : 'Terhis Tarihi Sec',
      cancelText: 'Iptal',
      confirmText: 'Sec',
    );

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
      _showSnackBar('Lutfen teslim ve terhis tarihlerini secin.');
      return;
    }

    if (_dischargeDate!.isBefore(_deliveryDate!)) {
      _showSnackBar('Terhis tarihi, teslim tarihinden once olamaz.');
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

    await widget.appState.saveProfile(profile);

    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);
    _showSnackBar('Bilgileriniz basariyla kaydedildi.');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appTokens;
    final dateFormat = DateFormat('dd.MM.yyyy');

    return Container(
      decoration: BoxDecoration(gradient: tokens.pageBackground),
      child: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
            children: [
              const PageHeader(
                title: 'Bilgilerim',
                subtitle: 'Kisisel ve askerlik bilgilerini guncelle.',
              ),
              const SizedBox(height: 18),
              PremiumCard(
                style: PremiumCardStyle.elevated,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _fullNameController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: 'Ad Soyad',
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _hometownController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: 'Memleket',
                        prefixIcon: Icon(Icons.home_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _dutyCityController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: 'Askerlik Yapilan Sehir',
                        prefixIcon: Icon(Icons.location_city_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _unitNameController,
                      textInputAction: TextInputAction.next,
                      validator: _requiredValidator,
                      decoration: const InputDecoration(
                        labelText: 'Birlik Adi',
                        prefixIcon: Icon(Icons.apartment_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DateInputField(
                      label: 'Teslim Tarihi',
                      value: _deliveryDate == null ? null : dateFormat.format(_deliveryDate!),
                      onTap: () => _pickDate(isDelivery: true),
                      icon: Icons.event_available_rounded,
                    ),
                    const SizedBox(height: 12),
                    _DateInputField(
                      label: 'Terhis Tarihi',
                      value: _dischargeDate == null ? null : dateFormat.format(_dischargeDate!),
                      onTap: () => _pickDate(isDelivery: false),
                      icon: Icons.flag_circle_rounded,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _shortNoteController,
                      maxLines: 3,
                      minLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Kisa Not (Opsiyonel)',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveProfile,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_rounded),
                        label: Text(_isSaving ? 'Kaydediliyor...' : 'Bilgileri Kaydet'),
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
          value ?? 'Tarih sec',
          style: TextStyle(
            color: value == null ? tokens.mutedText : Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
