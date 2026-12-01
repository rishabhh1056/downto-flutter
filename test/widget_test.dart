import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/app.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_mock_data.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  group('Formatters', () {
    test('formats rupees with Indian grouping', () {
      expect(Formatters.inr(499), '₹499');
      expect(Formatters.inr(54990), '₹54,990');
      expect(Formatters.inr(149000), '₹1,49,000');
      expect(Formatters.inr(12345678), '₹1,23,45,678');
    });

    test('discount percent', () {
      expect(Formatters.discountPercent(3499, 5999), 42);
      expect(Formatters.discountPercent(500, null), isNull);
      expect(Formatters.discountPercent(500, 400), isNull);
    });
  });

  group('Validators', () {
    test('mobile', () {
      expect(Validators.mobile('9876543210'), isNull);
      expect(Validators.mobile('+91 98765 43210'), isNull);
      expect(Validators.mobile('12345'), isNotNull);
      expect(Validators.mobile('5876543210'), isNotNull);
      expect(Validators.mobile(''), isNotNull);
    });

    test('name and message', () {
      expect(Validators.name('Rohit Sharma'), isNull);
      expect(Validators.name('R'), isNotNull);
      expect(Validators.message('short'), isNotNull);
      expect(Validators.message('Please share the best price'), isNull);
    });
  });

  group('Product filtering', () {
    final all = ProductMockData.products;

    test('category + subcategory', () {
      final result = MockProductRepository.applyFilter(
        all,
        const ProductFilter(categoryId: 'fashion', subcategoryId: 'footwear'),
      );
      expect(result, isNotEmpty);
      expect(result.every((p) => p.subcategoryId == 'footwear'), isTrue);
    });

    test('price range + sort', () {
      final result = MockProductRepository.applyFilter(
        all,
        const ProductFilter(
          priceRange: PriceRange.under1k,
          sort: ProductSort.priceLowToHigh,
        ),
      );
      expect(result.every((p) => p.price <= 1000), isTrue);
      for (var i = 1; i < result.length; i++) {
        expect(result[i].price >= result[i - 1].price, isTrue);
      }
    });

    test('text query', () {
      final result = MockProductRepository.applyFilter(
        all,
        const ProductFilter(query: 'saree'),
      );
      expect(result.map((p) => p.id), contains('p_saree'));
    });
  });

  testWidgets(
    'Opens on Consumer; Shopkeeper without account shows onboarding',
    (tester) async {
      await _pumpApp(tester, {});

      // Consumer is the default.
      expect(find.text('Consumer'), findsOneWidget);
      expect(find.text('Shopkeeper'), findsOneWidget);
      expect(find.text('Inquiries'), findsWidgets);

      await tester.tap(find.text('Shopkeeper'));
      await tester.pumpAndSettle();
      expect(find.text('Bring your shop online'), findsOneWidget);
      expect(find.text('Dashboard'), findsNothing);

      // Close goes back to the consumer app.
      await tester.tap(find.byTooltip('Back to shopping'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Bring your shop online'), findsNothing);
      expect(find.text('Consumer'), findsOneWidget);
    },
  );

  testWidgets('Shopkeeper with an account opens the dashboard directly', (
    tester,
  ) async {
    final account = ShopAccount(
      id: 'shop_test',
      ownerName: 'Ramesh Gupta',
      mobile: '9000000200',
      shopName: 'Gupta Electronics',
      categoryId: 'electronics',
      categoryName: 'Electronics',
      description: 'Mobiles, TVs and home appliances with service support.',
      area: 'MI Road',
      city: 'Jaipur',
      state: 'Rajasthan',
      pincode: '302001',
      whatsapp: '9000000200',
      createdAt: DateTime(2026, 11, 20),
    );
    await _pumpApp(tester, {
      PrefKeys.shopAccount: jsonEncode(account.toJson()),
    });

    await tester.tap(find.text('Shopkeeper'));
    await tester.pumpAndSettle();

    expect(find.text('Gupta Electronics'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Under review'), findsOneWidget);
    expect(find.text('Bring your shop online'), findsNothing);

    // Let mock repository delays finish before the test ends.
    await tester.pump(const Duration(seconds: 2));
  });

  test('ShopAccount JSON round-trip', () {
    final a = ShopAccount(
      id: 'x',
      ownerName: 'A B',
      mobile: '9000000000',
      shopName: 'Shop',
      categoryId: 'grocery',
      categoryName: 'Grocery',
      description: 'Daily needs and staples for the neighbourhood.',
      area: 'Area',
      city: 'City',
      state: 'Delhi',
      pincode: '110001',
      whatsapp: '9000000000',
      createdAt: DateTime(2026, 1, 2),
    );
    final b = ShopAccount.fromJson(
      jsonDecode(jsonEncode(a.toJson())) as Map<String, dynamic>,
    );
    expect(b.shopName, a.shopName);
    expect(b.status, ShopStatus.underReview);
    expect(b.createdAt, a.createdAt);
  });

  test('PIN code validator', () {
    expect(Validators.pincode('302001'), isNull);
    expect(Validators.pincode('012345'), isNotNull);
    expect(Validators.pincode('3020'), isNotNull);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  Map<String, Object> prefsValues,
) async {
  SharedPreferences.setMockInitialValues(signedInAsBothPrefs(prefsValues));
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
}
