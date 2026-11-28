import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/app.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  testWidgets(
    'New shopkeeper: onboarding -> 4-step registration -> dashboard',
    (tester) async {
      SharedPreferences.setMockInitialValues(signedInPrefs());
      final prefs = await SharedPreferences.getInstance();
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            ...mockRepoOverrides(),
          ],
          child: const NukkadMartApp(),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      // Toggle -> onboarding -> register
      await tester.tap(find.text('Shopkeeper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Register my shop'));
      await tester.pumpAndSettle();

      Finder field(int i) => find.byType(TextFormField).at(i);

      // Continue is blocked while required fields are empty.
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 1 of 4'), findsOneWidget);

      // Step 1 - owner
      await tester.enterText(field(0), 'Ramesh Gupta');
      await tester.enterText(field(1), '9000000200');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 2 of 4'), findsOneWidget);

      // Step 2 - shop
      await tester.enterText(field(0), 'Gupta General Store');
      await tester.tap(find.text('Grocery'));
      await tester.enterText(
        field(1),
        'Daily groceries, staples and spices for the neighbourhood.',
      );
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 3 of 4'), findsOneWidget);

      // Step 3 - location
      await tester.enterText(field(0), 'MI Road');
      await tester.enterText(field(1), 'Jaipur');
      await tester.enterText(field(2), '302001');
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Assam').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Step 4 of 4'), findsOneWidget);
      expect(find.text('Gupta General Store'), findsOneWidget);

      // Step 4 - confirm + submit
      await tester.tap(find.byType(Checkbox));
      await tester.tap(find.text('Submit for review'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Shop registered!'), findsOneWidget);
      expect(prefs.getString(PrefKeys.shopAccount), isNotNull);

      await tester.tap(find.text('Go to dashboard'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Gupta General Store'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    },
  );
}
