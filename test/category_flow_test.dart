import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_api.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/pages/product_form_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

class _Adapter implements HttpClientAdapter {
  final Map<String, (int, Object)> routes;

  _Adapter(this.routes);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final (status, body) =
        routes['${options.method} ${options.uri.path}'] ??
        (404, {'success': false, 'message': 'nope'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _electronics = Category(
  id: 'c1',
  name: 'Electronics',
  iconKey: 'electronics',
  subcategories: [
    Subcategory(id: 's1', name: 'Smartphones'),
    Subcategory(id: 's2', name: 'Laptops'),
  ],
);
const _fashion = Category(
  id: 'c2',
  name: 'Fashion',
  iconKey: 'fashion',
  subcategories: [Subcategory(id: 's3', name: 'Clothes')],
);

void main() {
  test(
    'CategoryApi: categories with subcategories; one failing detail is ok',
    () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = _Adapter({
          'GET /api/categories': (
            200,
            {
              'success': true,
              'data': {
                'categories': [
                  {'_id': 'c1', 'name': 'Electronics', 'parent': null},
                  {'_id': 'c2', 'name': 'Fashion', 'parent': null},
                  {
                    '_id': 'sub',
                    'name': 'Phones',
                    'parent': 'c1',
                  }, // not top level
                ],
              },
            },
          ),
          'GET /api/categories/c1': (
            200,
            {
              'success': true,
              'data': {
                'category': {
                  '_id': 'c1',
                  'name': 'Electronics',
                  'children': [
                    {'_id': 's1', 'name': 'Smartphones', 'isActive': true},
                    {'_id': 's9', 'name': 'Hidden', 'isActive': false},
                  ],
                },
              },
            },
          ),
          'GET /api/categories/c2': (
            500,
            {'success': false, 'message': 'boom'},
          ),
        });

      final tree = await CategoryApi(dio).fetchTree();
      expect(tree.map((c) => c.name), ['Electronics', 'Fashion']);
      expect(tree[0].subcategories.map((s) => s.name), ['Smartphones']);
      expect(tree[1].subcategories, isEmpty); // its detail call failed
    },
  );

  test('findShopCategory matches by id, else by name', () {
    const all = [_electronics, _fashion];
    expect(findShopCategory(all, id: 'c2')?.name, 'Fashion');
    expect(
      findShopCategory(all, id: 'old_id', name: ' electronics ')?.id,
      'c1',
    );
    expect(findShopCategory(all, id: 'x', name: 'Toys'), isNull);
  });

  testWidgets('Add product: category is locked, only a subcategory is picked', (
    tester,
  ) async {
    final shop = ShopAccount(
      id: 'shop1',
      ownerName: 'Owner',
      mobile: '9000000000',
      shopName: 'Shop',
      categoryId: 'c1',
      categoryName: 'Electronics',
      description: 'x' * 30,
      area: 'MG Road',
      city: 'Pune',
      state: 'Maharashtra',
      pincode: '411001',
      whatsapp: '9000000000',
      createdAt: DateTime(2026),
    );
    SharedPreferences.setMockInitialValues(
      signedInAsBothPrefs({PrefKeys.shopAccount: jsonEncode(shop.toJson())}),
    );
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(420, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...mockRepoOverrides(catalog: const [_electronics, _fashion]),
        ],
        child: const MaterialApp(home: ProductFormPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Category: read-only, no dropdown to change it.
    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Your shop category'), findsOneWidget);
    expect(find.text('Fashion'), findsNothing);

    // Subcategory: required, only this category's subcategories.
    expect(find.text('Subcategory *'), findsOneWidget);
    await tester.tap(find.text('Select a subcategory of Electronics'));
    await tester.pumpAndSettle();
    expect(find.text('Smartphones'), findsWidgets);
    expect(find.text('Laptops'), findsWidgets);
    expect(find.text('Clothes'), findsNothing); // other category's sub
  });
}
