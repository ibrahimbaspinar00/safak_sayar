import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/models/soldier_profile.dart';
import 'package:safak_sayar/services/app_state_service.dart';

import 'helpers/fake_cloud_sync_service.dart';

void main() {
  test(
    'cloud sync initializes, writes to cloud, reads from cloud, and restores after restart',
    () async {
      final backend = InMemoryCloudBackend();
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final firstAppState = AppStateService(
        cloudSyncService: FakeCloudSyncService(backend: backend),
        allowCloudWithoutAuth: true,
      );
      await firstAppState.initialize();

      expect(firstAppState.isCloudSyncActive, isTrue);
      expect(firstAppState.cloudUserId, isNotNull);
      expect(firstAppState.cloudSyncStatus, CloudSyncStatus.synced);

      final profileSaved = await firstAppState.saveProfile(_sampleProfile());
      final noteSaved = await firstAppState.addNote('Buluta yazilacak not');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(profileSaved, isTrue);
      expect(noteSaved, isTrue);
      expect(backend.profile?.fullName, _sampleFullName);
      expect(
        backend.notesById.values.any((n) => n.content.contains('Buluta')),
        isTrue,
      );

      SharedPreferences.setMockInitialValues(<String, Object>{});
      final secondAppState = AppStateService(
        cloudSyncService: FakeCloudSyncService(backend: backend),
        allowCloudWithoutAuth: true,
      );
      await secondAppState.initialize();

      expect(secondAppState.profile?.fullName, _sampleFullName);
      expect(secondAppState.notes, isNotEmpty);
      expect(
        secondAppState.notes.first.content,
        contains('Buluta yazilacak not'),
      );
      expect(secondAppState.cloudSyncStatus, CloudSyncStatus.synced);
    },
  );

  test(
    'cloud initialize failure does not crash app and local fallback continues',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final appState = AppStateService(
        cloudSyncService: FakeCloudSyncService(
          backend: InMemoryCloudBackend(),
          failInitialize: true,
        ),
        allowCloudWithoutAuth: true,
      );
      await appState.initialize();

      expect(appState.isCloudSyncActive, isFalse);
      expect(appState.cloudSyncStatus, CloudSyncStatus.error);

      final saved = await appState.addNote('Internet yokken local fallback');
      expect(saved, isTrue);
      expect(appState.notes.length, 1);
    },
  );

  test(
    'cloud write failure keeps local data and reports sync error state',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final appState = AppStateService(
        cloudSyncService: FakeCloudSyncService(
          backend: InMemoryCloudBackend(),
          failWrite: true,
        ),
        allowCloudWithoutAuth: true,
      );
      await appState.initialize();

      final saved = await appState.addNote('Bu not localde kalacak');
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(saved, isTrue);
      expect(appState.notes, isNotEmpty);
      expect(appState.cloudSyncStatus, CloudSyncStatus.error);
      expect(appState.cloudSyncStatusDetail, isNotNull);
    },
  );
}

const String _sampleFullName = 'E2E Test User';

SoldierProfile _sampleProfile() {
  return SoldierProfile(
    fullName: _sampleFullName,
    hometown: 'Ankara',
    dutyCity: 'Izmir',
    unitName: 'Test Birlik',
    deliveryDate: DateTime(2026, 1, 10),
    dischargeDate: DateTime(2026, 11, 10),
    shortNote: 'Bulut test profili',
  );
}
