import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nukkad_mart/consumer/features/categories/data/api_category_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/data/shop_inquiry_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/consumer/features/home/data/api_banner_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';

/// Serves canned JSON per request path (status, body) — no network.
class _FakeAdapter implements HttpClientAdapter {
  final Map<String, (int, Object)> routes;

  _FakeAdapter(this.routes);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final hit = routes[options.uri.path];
    final (status, body) = hit ?? (404, {'success': false, 'message': 'nope'});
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

Dio _dio(Map<String, (int, Object)> routes) =>
    Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = _FakeAdapter({
        for (final e in routes.entries) '/api${e.key}': e.value,
      });

Map<String, Object?> _shop(
  String id, {
  Object? category,
  Object? hours,
  Object? owner,
  List<Object> subs = const [],
}) => {
  '_id': id,
  'name': 'Shop $id',
  'address': {'city': 'Pune', 'area': 'MG Road'},
  'owner': owner,
  'category': category,
  'subcategories': subs,
  'openingHours': hours,
  'status': 'active',
};

void main() {
  _authTests();
  const electronics = {'_id': 'c1', 'name': 'Electronics', 'image': ''};

  test('One malformed shop never hides the others', () async {
    final dio = _dio({
      '/shops': (
        200,
        {
          'success': true,
          'data': {
            'shops': [
              // normal
              _shop(
                's1',
                category: electronics,
                hours: {
                  'open': '09:00',
                  'close': '21:00',
                  'days': ['Mon', 'Sat'],
                },
                owner: {'phone': '9000000001'},
              ),
              // free-text hours, no category, no owner
              _shop('s2', hours: '10:00 AM - 9:00 PM'),
              // category as a bare id string
              _shop('s3', category: 'c1', owner: {'phone': 9000000003}),
              // unusable: no _id
              {'name': 'broken'},
              'garbage',
            ],
            'pagination': {'pages': 1},
          },
        },
      ),
    });

    final shops = await ShopApi(dio).all();
    expect(shops.map((s) => s.id), ['s1', 's2', 's3']);
    expect(shops[0].openHours, 'Mon–Sat · 09:00 – 21:00');
    expect(shops[1].openHours, '10:00 AM - 9:00 PM');
    expect(shops[2].phone, '9000000003');
  });

  test('Subcategory lists use each shop\'s own subcategories', () async {
    final dio = _dio({
      '/shops': (
        200,
        {
          'success': true,
          'data': {
            'shops': [
              _shop(
                's1',
                category: electronics,
                subs: [
                  {'_id': 'phones', 'name': 'Phones'},
                ],
              ),
              _shop('s2', category: electronics), // no subcategory
            ],
            'pagination': {'pages': 1},
          },
        },
      ),
    });
    final repo = ApiVendorRepository(ShopApi(dio));

    final phones = await repo.getVendorsByCategory(
      'c1',
      subcategoryId: 'phones',
    );
    expect(phones.map((s) => s.id), ['s1']);
    final laptops = await repo.getVendorsByCategory(
      'c1',
      subcategoryId: 'laptops',
    );
    expect(laptops, isEmpty);
  });

  test(
    'Categories still load when shops or one category detail fail',
    () async {
      final dio = _dio({
        '/categories': (
          200,
          {
            'success': true,
            'data': {
              'categories': [
                {
                  '_id': 'c1',
                  'name': 'Electronics',
                  'parent': null,
                  'image': '',
                },
                {
                  '_id': 'c2',
                  'name': 'Fashion',
                  'parent': null,
                  'image': 'https://x/y.jpg',
                },
              ],
            },
          },
        ),
        '/categories/c1': (
          200,
          {
            'success': true,
            'data': {
              'category': {
                '_id': 'c1',
                'name': 'Electronics',
                'children': [
                  {'_id': 'phones', 'name': 'Phones', 'isActive': true},
                ],
              },
            },
          },
        ),
        '/categories/c2': (500, {'success': false, 'message': 'boom'}),
        '/shops': (500, 'not json object'),
      });

      final cats = await ApiCategoryRepository(
        dio,
        ShopApi(dio),
      ).getCategories();
      expect(cats.map((c) => c.name), ['Electronics', 'Fashion']);
      expect(cats[0].subcategories.single.name, 'Phones');
      expect(cats[1].subcategories, isEmpty);
      expect(cats[1].imageUrl, 'https://x/y.jpg');
      expect(cats.every((c) => c.shopCount == 0), isTrue);
    },
  );

  test('apiError gives specific, readable messages', () async {
    Future<ApiException> call(int status, Object body) async {
      final dio = _dio({'/shops': (status, body)});
      try {
        await ShopApi(dio).all();
      } catch (e) {
        return e as ApiException;
      }
      fail('expected an error');
    }

    expect(
      (await call(401, {'success': false, 'message': 'Invalid token'})).message,
      contains('session has expired'),
    );
    expect(
      (await call(400, {
        'success': false,
        'message': 'Validation failed',
        'errors': [
          {'field': 'x', 'message': 'bad x'},
        ],
      })).message,
      'Validation failed: bad x',
    );
    expect(
      (await call(502, 'Bad gateway html')).message,
      contains('Server problem (502)'),
    );
  });

  test('Banners: active ones with an image load; link is kept', () async {
    final dio = _dio({
      '/banners': (
        200,
        {
          'success': true,
          'data': {
            'banners': [
              {
                '_id': 'b1',
                'image': 'https://img/a.jpg',
                'link': 'https://nukkad.com/offers',
                'isActive': true,
              },
              {'_id': 'b2', 'image': 'https://img/b.jpg', 'isActive': false},
              {'_id': 'b3', 'image': 'uploads/x', 'isActive': true},
              {'_id': 'b4', 'image': 'https://img/d.jpg', 'link': ''},
            ],
            'total': 4,
          },
        },
      ),
    });
    final banners = await ApiBannerRepository(dio).getHomeBanners();
    expect(banners.map((b) => b.id), ['b1', 'b4']);
    expect(banners[0].linkUrl, 'https://nukkad.com/offers');
    expect(banners[0].title, isEmpty);
    expect(banners[1].linkUrl, isNull);
  });
}

void _authTests() {
  test(
    'verify-otp "No shopkeeper account found" means: register next',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dio = _dio({
        '/auth/verify-otp': (
          404,
          {
            'success': false,
            'message': 'No shopkeeper account found for this phone number',
          },
        ),
      });
      final repo = ApiAuthRepository(dio, prefs);

      expect(
        await repo.verifyOtp('9000000000', '123456', role: 'shopkeeper'),
        isNull,
      );
      expect(repo.currentPhone(), '9000000000'); // kept for the form

      // A genuinely wrong OTP is still an error.
      final bad = ApiAuthRepository(
        _dio({
          '/auth/verify-otp': (
            400,
            {'success': false, 'message': 'Invalid OTP'},
          ),
        }),
        prefs,
      );
      expect(
        () => bad.verifyOtp('9000000000', '000000'),
        throwsA(isA<InvalidOtpException>()),
      );
    },
  );

  test('Banner with a shop opens that shop; link is only a fallback', () async {
    final dio = _dio({
      '/banners': (
        200,
        {
          'success': true,
          'data': {
            'banners': [
              {
                '_id': 'b1',
                'image': 'https://img/a.jpg',
                'shop': {'_id': 'shop1', 'name': 'Kumar Electronics'},
                'link': 'https://ignored.example',
              },
              {
                '_id': 'b2',
                'image': 'https://img/b.jpg',
                'shop': 'shop2',
                'link': '',
              },
              {
                '_id': 'b3',
                'image': 'https://img/c.jpg',
                'link': 'https://nukkad.com/offers',
              },
            ],
          },
        },
      ),
    });
    final b = await ApiBannerRepository(dio).getHomeBanners();
    expect(b[0].targetId, 'shop1');
    expect(b[0].linkUrl, isNull);
    expect(b[0].ctaLabel, 'Visit shop');
    expect(b[1].targetId, 'shop2');
    expect(b[2].targetId, isNull);
    expect(b[2].linkUrl, 'https://nukkad.com/offers');
  });

  test(
    'Shop inquiries: list is parsed, status update sends new/contacted/converted',
    () async {
      final dio = _dio({
        '/inquiries': (
          200,
          {
            'success': true,
            'data': {
              'inquiries': [
                {
                  '_id': 'i1',
                  'product': {'_id': 'p1', 'name': 'Dal', 'sellingPrice': 120},
                  'products': [
                    {
                      '_id': 'p1',
                      'name': 'Dal',
                      'image': 'https://img/dal.jpg',
                      'sellingPrice': 120,
                    },
                    {'_id': 'p2', 'name': 'Rice', 'sellingPrice': 60},
                  ],
                  'consumer': {'name': 'Rahul', 'phone': '8368135808'},
                  'name': 'Rahul Sharma',
                  'phone': '8368135808',
                  'city': 'Delhi',
                  'message': 'Price?',
                  'status': 'answered',
                  'createdAt': '2026-12-01T08:21:02.886Z',
                },
                'garbage',
                {
                  '_id': 'i2',
                  'name': 'Sita',
                  'status': 'new',
                  'createdAt': '2026-12-02T08:00:00.000Z',
                },
              ],
              'pagination': {'pages': 1},
            },
          },
        ),
        '/inquiries/i1/status': (200, {'success': true}),
      });
      final repo = ApiShopInquiryRepository(dio);

      final list = await repo.getInquiries();
      expect(list.map((e) => e.id), ['i2', 'i1']); // newest first, junk skipped
      final i1 = list.last;
      expect(i1.customerName, 'Rahul Sharma');
      expect(i1.productName, 'Dal +1 more');
      expect(i1.items.length, 2);
      expect(i1.status, ShopInquiryStatus.contacted); // "answered" = contacted
      expect(list.first.status, ShopInquiryStatus.newInquiry);

      expect(
        await repo.updateStatus('i1', ShopInquiryStatus.converted),
        isNull,
      );
      // "Rejected" is not accepted by the server: never sent.
      expect(
        () => repo.updateStatus('i1', ShopInquiryStatus.rejected),
        throwsA(isA<ApiException>()),
      );
    },
  );
}
