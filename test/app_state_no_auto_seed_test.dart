import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/services/app_state_service.dart';

void main() {
  test('Initialize does not auto-load demo profile and notes', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final appState = AppStateService();
    await appState.initialize();

    expect(appState.profile, isNull);
    expect(appState.notes, isEmpty);
  });
}
