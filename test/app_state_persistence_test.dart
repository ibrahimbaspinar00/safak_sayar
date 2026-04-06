import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/services/app_state_service.dart';

void main() {
  test('Notes stay on device across app restarts', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final firstAppState = AppStateService();
    await firstAppState.initialize();

    await firstAppState.resetAllData();
    await firstAppState.addNote('Uygulama kapanip acilsa da kalmali');

    final firstSavedId = firstAppState.notes.first.id;
    final firstSavedContent = firstAppState.notes.first.content;

    final secondAppState = AppStateService();
    await secondAppState.initialize();

    final restoredNote = secondAppState.notes.firstWhere(
      (note) => note.id == firstSavedId,
    );

    expect(restoredNote.content, firstSavedContent);
  });
}
