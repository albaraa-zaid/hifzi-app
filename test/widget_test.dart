import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hifzi/main.dart';
import 'package:hifzi/services/storage_service.dart';

void main() {
  testWidgets('HifziApp builds cleanly', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarding_done': true,
      'is_dark': false,
      'font_size': 24.0,
      'reciter_code': 'ar.alafasy',
    });
    await StorageService.init();

    await tester.pumpWidget(const HifziApp());
    await tester.pump();

    expect(find.byType(HifziApp), findsOneWidget);
  });
}
