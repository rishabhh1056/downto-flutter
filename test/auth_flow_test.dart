import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/app.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/pages/home_page.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

Future<SharedPreferences> _pump(
  WidgetTester tester,
  Map<String, Object> values,
) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...mockRepoOverrides(),
        // The OTP flow is tested against the offline mock, not the live API.
        authRepositoryProvider.overrideWith((ref) => MockAuthRepository(prefs)),
      ],
      child: const NukkadMartApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return prefs;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _sendAndVerify(WidgetTester tester, String mobile) async {
  await tester.enterText(find.byType(TextFormField), mobile);
  await tester.tap(find.text('Send OTP'));
  await _settle(tester);
  expect(find.text('Verify your number'), findsOneWidget);
  expect(
    find.textContaining('+91 ${mobile.substring(0, 5)} ${mobile.substring(5)}'),
    findsOneWidget,
  );

  // Wrong OTP shows an error and stays on the screen.
  await tester.enterText(find.byType(TextField), '111111');
  await _settle(tester);
  expect(find.text('Incorrect OTP. Please try again.'), findsOneWidget);

  await tester.enterText(find.byType(TextField), MockAuthRepository.demoOtp);
  await _settle(tester);
}

void main() {
  testWidgets('New customer: send OTP -> verify -> register -> Home', (
    tester,
  ) async {
    final prefs = await _pump(tester, {});

    // Signed out: app opens on Send OTP, not Home.
    expect(find.text('Welcome to Nukkad Mart'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);

    // Invalid number is rejected.
    await tester.enterText(find.byType(TextFormField), '12345');
    await tester.tap(find.text('Send OTP'));
    await _settle(tester);
    expect(find.text('Enter a valid 10-digit mobile number'), findsOneWidget);

    await _sendAndVerify(tester, '9812345678');

    // New number -> registration with the verified number prefilled.
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('+91 98123 45678'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Priya Verma');
    await tester.enterText(fields.at(2), 'Jaipur');
    await tester.enterText(fields.at(3), '302017');
    await tester.enterText(fields.at(4), 'priya@example.com');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await _settle(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Consumer'), findsOneWidget);
    expect(prefs.getString(PrefKeys.customerSession), '9812345678');
  });

  testWidgets('Returning customer skips registration', (tester) async {
    await _pump(tester, signedInPrefs()..remove(PrefKeys.customerSession));

    expect(find.text('Welcome to Nukkad Mart'), findsOneWidget);
    await _sendAndVerify(tester, testCustomer.mobile);

    expect(find.text('Create your account'), findsNothing);
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Signed-in customer opens Home directly', (tester) async {
    await _pump(tester, signedInPrefs());
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Welcome to Nukkad Mart'), findsNothing);
  });

  testWidgets(
    'Same number as shopkeeper: Shopkeeper toggle asks for OTP once, then '
    'shop onboarding (no shopkeeper account yet)',
    (tester) async {
      await _pump(tester, signedInPrefs());
      expect(find.byType(HomePage), findsOneWidget);

      // Consumer is signed in, shopkeeper session is missing -> verify first.
      await tester.tap(find.text('Shopkeeper'));
      await _settle(tester);
      expect(find.text('Continue as Shopkeeper'), findsOneWidget);
      expect(find.text('+91 98765 00000'), findsOneWidget);

      await tester.tap(find.text('Send OTP'));
      await _settle(tester);
      expect(find.text('Verify your number'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        MockAuthRepository.demoOtp,
      );
      await _settle(tester);

      // No shop account for this number -> shop onboarding / registration.
      // Straight to the shop registration form, number locked.
      expect(find.text('Register your shop'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.byType(HomePage), findsNothing);
    },
  );

  testWidgets('Shopkeeper login on the login screen for a new number goes to '
      'shop onboarding, not consumer registration', (tester) async {
    await _pump(tester, {});
    await tester.tap(find.text('Shopkeeper'));
    await _settle(tester);

    await tester.enterText(find.byType(TextFormField), '9812345678');
    await tester.tap(find.text('Send OTP'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), MockAuthRepository.demoOtp);
    await _settle(tester);

    expect(find.text('Create your account'), findsNothing);
    // Straight to the shop registration form, number locked.
    expect(find.text('Register your shop'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    // The verified number is pre-filled and cannot be edited.
    expect(find.text('9812345678'), findsOneWidget);
    final mobile = tester.widget<TextField>(
      find.widgetWithText(TextField, '9812345678'),
    );
    expect(mobile.enabled, isFalse);
  });
}
