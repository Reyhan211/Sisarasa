import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sisarasa/main.dart';

Future<void> _openApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: SisaRasaApp()));
  await tester.pump(); // biarkan pembacaan preferensi selesai
  await tester.pump(const Duration(seconds: 3)); // lewati splash
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('returning users go from the splash to the sign in screen', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarded': true});
    await _openApp(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
  });

  testWidgets('first launch shows onboarding, and Skip leads to sign in', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await _openApp(tester);

    expect(find.text('Rescue good food'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });
}
