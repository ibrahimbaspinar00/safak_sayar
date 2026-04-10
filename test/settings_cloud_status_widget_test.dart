import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/config/app_strings.dart';
import 'package:safak_sayar/services/app_state_service.dart';
import 'package:safak_sayar/theme/app_theme.dart';
import 'package:safak_sayar/views/settings_view.dart';

import 'helpers/fake_cloud_sync_service.dart';

void main() {
  testWidgets('Settings shows synced cloud status when cloud sync succeeds', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final appState = AppStateService(
      cloudSyncService: FakeCloudSyncService(backend: InMemoryCloudBackend()),
      allowCloudWithoutAuth: true,
    );
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: Scaffold(body: SettingsView(appState: appState)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text(SettingsStrings.cloudSyncSynced), findsOneWidget);
  });

  testWidgets('Settings shows cloud error status when cloud init fails', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final appState = AppStateService(
      cloudSyncService: FakeCloudSyncService(
        backend: InMemoryCloudBackend(),
        failInitialize: true,
      ),
      allowCloudWithoutAuth: true,
    );
    await appState.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        home: Scaffold(body: SettingsView(appState: appState)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pumpAndSettle();

    expect(find.text(SettingsStrings.cloudSyncError), findsOneWidget);
  });
}
