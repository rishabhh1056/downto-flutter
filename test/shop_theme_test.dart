import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/data/shop_account_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records the request and answers with canned JSON.
class _Adapter implements HttpClientAdapter {
  final Map<String, Object> responses; // "METHOD /path" -> body
  final requests = <RequestOptions>[];

  _Adapter(this.responses);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final body =
        responses['${options.method} ${options.uri.path}'] ??
        {'success': false, 'message': 'nope'};
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ShopTheme', () {
    test('invalid / empty colours give no theme (default look)', () {
      expect(ShopTheme.fromHex(null), isNull);
      expect(ShopTheme.fromHex(''), isNull);
      expect(ShopTheme.fromHex('blue'), isNull);
      expect(ShopTheme.normalize('4a90e2'), '#4A90E2');
    });

    test('every palette colour is soft: light card, readable page', () {
      for (final o in ShopTheme.palette) {
        final t = ShopTheme.fromHex(o.hex)!;
        final l = HSLColor.fromColor(t.accent).lightness;
        expect(l, inInclusiveRange(0.45, 0.75), reason: o.name);
        // Card + page backgrounds are very light tints.
        expect(t.background.computeLuminance(), greaterThan(0.8));
        expect(t.header.computeLuminance(), greaterThan(0.7));
      }
    });

    test('a dark colour from the server is lightened, never used as is', () {
      final t = ShopTheme.fromHex('#0A0A30')!;
      expect(
        HSLColor.fromColor(t.accent).lightness,
        greaterThanOrEqualTo(0.47),
      );
      expect(t.background.computeLuminance(), greaterThan(0.8));
    });
  });

  test('Shop list: colour + logo are read from the API', () {
    final v = ShopApi.tryParse({
      '_id': 's1',
      'name': 'Shop',
      'color': '#e24a84',
      'image': 'https://img/logo.png',
    })!;
    expect(v.colorHex, '#E24A84');
    expect(v.logoUrl, 'https://img/logo.png');

    final empty = ShopApi.tryParse({
      '_id': 's2',
      'name': 'Shop',
      'color': '',
      'image': '',
    })!;
    expect(empty.colorHex, isNull);
    expect(empty.logoUrl, isNull);
  });

  test('ShopAccount.fromMe reads colour and logo', () {
    final a = ShopAccount.fromMe({
      'user': {'name': 'Owner', 'phone': '9000000000'},
      'shop': {
        '_id': 's1',
        'name': 'Shop',
        'color': '#4A90E2',
        'image': 'https://img/logo.png',
        'status': 'active',
      },
    })!;
    expect(a.colorHex, '#4A90E2');
    expect(a.logoUrl, 'https://img/logo.png');
    expect(ShopAccount.fromJson(a.toJson()).colorHex, '#4A90E2');
  });

  test(
    'Shop update sends only changed fields: never mobile or documents',
    () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.shopkeeperMe: jsonEncode({
          'user': {'name': 'Owner', 'phone': '9000000000'},
          'shop': {
            '_id': 's1',
            'name': 'Old Name',
            'description': 'Old about text',
            'color': '#4A90E2',
            'status': 'active',
          },
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final adapter = _Adapter({
        'PUT /api/shops/s1': {'success': true},
        'GET /api/auth/me': {
          'success': true,
          'data': {
            'user': {'name': 'Owner', 'phone': '9000000000'},
            'shop': {
              '_id': 's1',
              'name': 'Old Name',
              'description': 'New about text',
              'color': '#E24A84',
              'image': 'https://img/new.png',
            },
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      final repo = ApiShopAccountRepository(dio, prefs);

      final before = repo.current()!;
      final updated = await repo.update(
        before.copyWith(description: 'New about text', colorHex: '#E24A84'),
      );

      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final sent = {
        for (final f in (put.data as FormData).fields) f.key: f.value,
      };
      expect(sent['aboutShop'], 'New about text');
      expect(sent['color'], '#E24A84');
      expect(sent.containsKey('mobile'), isFalse);
      expect(sent.containsKey('shopName'), isFalse); // unchanged
      expect(
        (put.data as FormData).files.map((f) => f.key),
        isNot(contains('aadharCard')),
      );

      // The app now shows what the server saved (incl. the new logo URL).
      expect(updated.logoUrl, 'https://img/new.png');
      expect(updated.colorHex, '#E24A84');
    },
  );

  test(
    'Shop update: website / Instagram are normalised, banner is detailimage',
    () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.shopkeeperMe: jsonEncode({
          'user': {'name': 'Owner', 'phone': '9000000000'},
          'shop': {'_id': 's1', 'name': 'Shop', 'status': 'active'},
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final adapter = _Adapter({
        'PUT /api/shops/s1': {'success': true},
        'GET /api/auth/me': {
          'success': true,
          'data': {
            'user': {'name': 'Owner', 'phone': '9000000000'},
            'shop': {
              '_id': 's1',
              'name': 'Shop',
              'website': 'https://shop.com',
              'instagram': 'https://instagram.com/shop',
              'detailimage': 'https://img/banner.jpg',
            },
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      final repo = ApiShopAccountRepository(dio, prefs);

      final updated = await repo.update(
        repo.current()!.copyWith(website: 'shop.com', instagram: '@shop'),
      );

      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final sent = {
        for (final f in (put.data as FormData).fields) f.key: f.value,
      };
      expect(sent['website'], 'https://shop.com');
      expect(sent['instagram'], 'https://instagram.com/shop');
      // What the server stored is what the app shows (banner included).
      expect(updated.bannerUrl, 'https://img/banner.jpg');
      expect(updated.website, 'https://shop.com');
    },
  );

  test(
    'Shops: website, Instagram and banner come from the API (or are null)',
    () {
      final v = ShopApi.tryParse({
        '_id': 's1',
        'name': 'Shop',
        'website': 'https://amitelectronics.com',
        'instagram': 'https://instagram.com/amitelectronics',
        'detailimage': 'https://img/detail.jpg',
      })!;
      expect(v.website, 'https://amitelectronics.com');
      expect(v.instagram, 'https://instagram.com/amitelectronics');
      expect(v.bannerUrl, 'https://img/detail.jpg');

      final none = ShopApi.tryParse({
        '_id': 's2',
        'name': 'Shop',
        'website': '',
        'instagram': '',
      })!;
      expect(none.website, isNull);
      expect(none.instagram, isNull);
    },
  );
}
