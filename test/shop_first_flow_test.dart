import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/app.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/pages/home_page.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

/// Consumer flow: Home (shops by category, no products) -> category shops
/// (subcategory filter) -> shop page (products grouped by subcategory).
void main() {
  test('Category shops: shops in the customer city come first', () async {
    final shops = await const MockVendorRepository().getVendorsByCategory(
      'beauty',
      nearCity: 'Jaipur',
    );
    expect(shops.first.city, 'Jaipur');
    expect(shops.every((v) => v.categoryId == 'beauty'), isTrue);
  });

  testWidgets(
    'Home lists shops by category; shop shows products by subcategory',
    (tester) async {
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

      // Home: no product sections.
      expect(find.text('Trending now'), findsNothing);
      expect(find.text('Latest products'), findsNothing);
      expect(find.text('Featured products'), findsNothing);

      // Electronics shops filtered to "Audio".
      final router = GoRouter.of(tester.element(find.byType(HomePage)));
      router.push(
        AppRoutes.shopList(categoryId: 'electronics', subcategoryId: 'audio'),
      );
      await _settle(tester);
      expect(find.text('Electronics shops'), findsOneWidget);
      expect(find.text('Shree Balaji Electronics'), findsOneWidget);
      expect(find.text('Mobile Point Gallery'), findsOneWidget);
      // Rich shop cards: address + quick actions.
      expect(find.textContaining('Nearby shops around'), findsOneWidget);
      expect(find.textContaining('JLN Marg'), findsOneWidget);
      expect(find.text('WhatsApp'), findsNWidgets(2));
      expect(find.text('Directions'), findsNWidgets(2));

      // Shop opens on the Audio section.
      await tester.tap(find.text('Mobile Point Gallery'));
      await _settle(tester);
      expect(find.text('Wired Studio Headphones'), findsOneWidget);
      expect(find.text('Reels (1)'), findsOneWidget);
      expect(find.text('5G Smartphone, 6 GB RAM / 128 GB'), findsNothing);

      // "All" shows every subcategory as its own section.
      await tester.tap(find.text('All'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Mobiles'), findsOneWidget);
      expect(find.text('5G Smartphone, 6 GB RAM / 128 GB'), findsOneWidget);
    },
  );
}

/// Pumps a few frames so route transitions finish and mock repositories
/// (which simulate latency) resolve. The home banner auto-scrolls, so
/// pumpAndSettle cannot be used.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
