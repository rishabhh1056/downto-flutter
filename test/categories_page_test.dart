import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/app.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/pages/home_page.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

/// Categories tab follows the shop-first flow: pick a category -> its nearby
/// shops appear right away, filterable by subcategory.
void main() {
  testWidgets('Categories tab lists shops of the selected category', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(signedInPrefs());
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(400, 900));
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

    GoRouter.of(tester.element(find.byType(HomePage))).go(AppRoutes.categories);
    await _settle(tester);

    // First category (Electronics) shows its shops immediately.
    expect(find.text('Shree Balaji Electronics'), findsOneWidget);
    expect(find.text('Mobile Point Gallery'), findsOneWidget);

    // Switch to Grocery.
    await tester.tap(find.text('Grocery').first);
    await _settle(tester);
    expect(find.text('Annapurna Kirana & Spices'), findsOneWidget);
    expect(find.text('Gupta General Store'), findsOneWidget);

    // Subcategory filter: only Annapurna sells spices.
    final chipRow = find.ancestor(
      of: find.text('All'),
      matching: find.byType(ListView),
    );
    await tester.dragUntilVisible(
      find.textContaining('Spices & Masala'),
      chipRow,
      const Offset(-120, 0),
    );
    await tester.ensureVisible(find.textContaining('Spices & Masala'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('Spices & Masala'));
    await _settle(tester);
    expect(find.text('Annapurna Kirana & Spices'), findsOneWidget);
    expect(find.text('Gupta General Store'), findsNothing);
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
