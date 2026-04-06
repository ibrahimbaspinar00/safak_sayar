import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:safak_sayar/models/note_item.dart';
import 'package:safak_sayar/models/soldier_profile.dart';
import 'package:safak_sayar/services/app_state_service.dart';
import 'package:safak_sayar/services/local_storage_service.dart';

class _ThrowingNotesStorage extends LocalStorageService {
  @override
  Future<ThemeMode> loadThemeMode() async => ThemeMode.system;

  @override
  Future<SoldierProfile?> loadProfile() async {
    return SoldierProfile(
      fullName: 'Test User',
      hometown: 'Ankara',
      dutyCity: 'Isparta',
      unitName: 'Test Unit',
      deliveryDate: DateTime(2026, 1, 1),
      dischargeDate: DateTime(2026, 12, 31),
      shortNote: '',
    );
  }

  @override
  Future<List<NoteItem>> loadNotes() async {
    throw const LocalStorageException('forced notes failure');
  }
}

void main() {
  test('initialize falls back per section when one storage read fails', () async {
    final appState = AppStateService(storageService: _ThrowingNotesStorage());

    await appState.initialize();

    expect(appState.themeMode, ThemeMode.system);
    expect(appState.profile?.fullName, 'Test User');
    expect(appState.notes, isEmpty);
    expect(appState.errorMessage, isNotNull);
    expect(appState.errorMessage, contains('notlar'));
    expect(appState.isLoading, isFalse);
  });
}
