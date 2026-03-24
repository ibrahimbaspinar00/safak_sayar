import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safak_sayar/main.dart';

void main() {
  testWidgets('Bottom navigation appears after launch', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const SafakSayarApp());
    await tester.pumpAndSettle();

    expect(find.text('Ana Sayfa'), findsOneWidget);
    expect(find.text('Bilgilerim'), findsOneWidget);
    expect(find.text('Notlar'), findsOneWidget);
    expect(find.text('Ayarlar'), findsOneWidget);
  });
}
