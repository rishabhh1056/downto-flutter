import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/location/distance.dart';
import 'package:nukkad_mart/core/location/location_permission.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/widgets/image_viewer.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:nukkad_mart/core/utils/media_picker.dart';
import 'package:nukkad_mart/shopkeeper/features/account/data/shop_account_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/widgets/shop_form_sections.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  final Map<String, Object> responses;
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

const _pan = 'Enter a valid PAN number';
const _epic = 'Enter a valid EPIC number (3 letters + 7 digits)';

void main() {
  Future<void> openSheet(WidgetTester tester, MediaKind kind) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => pickMedia(context, kind: kind),
              child: const Text('pick'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
  }

  testWidgets('Photo: camera or gallery', (tester) async {
    await openSheet(tester, MediaKind.image);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Choose a file'), findsNothing);
  });

  testWidgets('Video: record or gallery', (tester) async {
    await openSheet(tester, MediaKind.video);
    expect(find.text('Record a video'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
  });

  testWidgets('Document: camera, gallery or a file (PDF)', (tester) async {
    await openSheet(tester, MediaKind.document);
    expect(find.text('Take a photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
    expect(find.text('Choose a file'), findsOneWidget);
  });

  Future<GlobalKey<FormState>> pumpLocation(
    WidgetTester tester,
    ShopFormData data, {
    required bool registration,
  }) async {
    final key = GlobalKey<FormState>();
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Form(
                key: key,
                child: ShopLocationSection(
                  data: data,
                  onChanged: () {},
                  showDocuments: registration,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return key;
  }

  ShopFormData filled() => ShopFormData()
    ..gstNumber.text = '07AAAAA0000A1Z5'
    ..area.text = 'MG Road'
    ..city.text = 'Pune'
    ..pincode.text = '411001'
    ..state = 'Maharashtra';

  testWidgets('Registration: PAN and Voter ID are optional, but validated', (
    tester,
  ) async {
    final data = filled();
    final key = await pumpLocation(tester, data, registration: true);
    expect(find.text('PAN number (optional)'), findsOneWidget);
    expect(find.text('Voter ID / EPIC number (optional)'), findsOneWidget);

    // Both empty is fine.
    key.currentState!.validate();
    await tester.pump();
    expect(find.text(_pan), findsNothing);
    expect(find.text(_epic), findsNothing);

    data.panNumber.text = 'abc';
    data.epicNumber.text = '123';
    key.currentState!.validate();
    await tester.pump();
    expect(find.text(_pan), findsOneWidget);
    expect(find.text(_epic), findsOneWidget);

    data.panNumber.text = 'abcde1234f'; // lower case is accepted
    data.epicNumber.text = 'ABC1234567';
    key.currentState!.validate();
    await tester.pump();
    expect(find.text(_pan), findsNothing);
    expect(find.text(_epic), findsNothing);
  });

  testWidgets('Edit shop: GST and identity details are read-only', (
    tester,
  ) async {
    final data = filled()..panNumber.text = 'ABCDE1234F';
    await pumpLocation(tester, data, registration: false);

    expect(find.text('Business / identity details'), findsOneWidget);
    expect(find.text('07AAAAA0000A1Z5'), findsOneWidget);
    expect(find.text('ABCDE1234F'), findsOneWidget);
    // No input for them and no document upload: only address, city, PIN,
    // website and Instagram stay editable.
    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.text('Aadhaar card'), findsNothing);
  });

  test(
    'Shop update: category can change, GST never goes to the server',
    () async {
      SharedPreferences.setMockInitialValues({
        PrefKeys.shopkeeperMe: jsonEncode({
          'user': {'name': 'Owner', 'phone': '9000000000'},
          'shop': {
            '_id': 's1',
            'name': 'Shop',
            'category': {'_id': 'c1', 'name': 'Electronics'},
            'gstNumber': '07AAAAA0000A1Z5',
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
              'name': 'Shop',
              'category': {'_id': 'c2', 'name': 'Fashion'},
            },
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      final repo = ApiShopAccountRepository(dio, prefs);

      final updated = await repo.update(
        repo.current()!.copyWith(
          categoryId: 'c2',
          categoryName: 'Fashion',
          gstNumber: '99ZZZZZ9999Z9Z9', // must be ignored
        ),
      );

      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final sent = {
        for (final f in (put.data as FormData).fields) f.key: f.value,
      };
      expect(sent['shopCategory'], 'Fashion');
      expect(sent.containsKey('gstNumber'), isFalse);
      expect(sent.containsKey('mobile'), isFalse);
      expect(updated.categoryName, 'Fashion');
    },
  );

  group('Shop update: banners are kept, added and removed', () {
    const a = 'https://x.test/a.jpg';
    const b = 'https://x.test/b.jpg';

    Future<(ApiShopAccountRepository, _Adapter)> setUp(
      List<String> banners,
    ) async {
      final me = {
        'user': {'name': 'Owner', 'phone': '9000000000'},
        'shop': {
          '_id': 's1',
          'name': 'Shop',
          'category': {'_id': 'c1', 'name': 'Electronics'},
          'detailimages': banners,
        },
      };
      SharedPreferences.setMockInitialValues({
        PrefKeys.shopkeeperMe: jsonEncode(me),
      });
      final prefs = await SharedPreferences.getInstance();
      final adapter = _Adapter({
        'PUT /api/shops/s1': {'success': true},
        'GET /api/auth/me': {'success': true, 'data': me},
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      return (ApiShopAccountRepository(dio, prefs), adapter);
    }

    Map<String, String> sent(_Adapter adapter) {
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      return {for (final f in (put.data as FormData).fields) f.key: f.value};
    }

    test('delete: the banner URL goes in removeDetailImages', () async {
      final (repo, adapter) = await setUp([a, b]);
      await repo.update(repo.current()!, removeBannerUrls: const [a]);
      final fields = sent(adapter);
      expect(jsonDecode(fields['removeDetailImages']!), [a]);
      expect(fields.containsKey('shopName'), isFalse);
    });

    test('add: only the new file is sent (the server appends it)', () async {
      final (repo, adapter) = await setUp([a, b]);
      final file = File('${Directory.systemTemp.path}/banner_test.png')
        ..writeAsBytesSync([1, 2, 3]);
      await repo.update(repo.current()!, bannerPaths: [file.path]);
      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final form = put.data as FormData;
      expect(form.files.single.key, 'detailimage');
      expect(form.fields.any((f) => f.key == 'removeDetailImages'), isFalse);
    });
  });

  test('Several banners: parsed from the API (list or single)', () {
    final many = ShopApi.tryParse({
      '_id': 's1',
      'name': 'Shop',
      'detailimage': ['https://img/1.jpg', 'https://img/2.jpg', 'uploads/x'],
    })!;
    expect(many.bannerUrl, 'https://img/1.jpg'); // cover
    expect(many.banners, ['https://img/1.jpg', 'https://img/2.jpg']);

    final one = ShopApi.tryParse({
      '_id': 's2',
      'name': 'Shop',
      'detailimage': 'https://img/only.jpg',
    })!;
    expect(one.banners, ['https://img/only.jpg']);

    final none = ShopApi.tryParse({'_id': 's3', 'name': 'Shop'})!;
    expect(none.banners, isEmpty);

    final account = ShopAccount.fromMe({
      'user': {'phone': '9000000000'},
      'shop': {
        '_id': 's1',
        'name': 'Shop',
        'detailimage': ['https://img/1.jpg', 'https://img/2.jpg'],
      },
    })!;
    expect(account.bannerUrls.length, 2);
    expect(ShopAccount.fromJson(account.toJson()).bannerUrls.length, 2);
  });

  test(
    'Shop update uploads every new banner as its own detailimage part',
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
            'user': {'phone': '9000000000'},
            'shop': {
              '_id': 's1',
              'name': 'Shop',
              'detailimage': ['https://img/a.jpg', 'https://img/b.jpg'],
            },
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      final repo = ApiShopAccountRepository(dio, prefs);

      final files = [
        for (var i = 0; i < kMaxShopBanners + 2; i++) // more than allowed
          File('${Directory.systemTemp.path}/nukkad_banner_$i.jpg')
            ..writeAsBytesSync([i, 1, 2]),
      ];
      addTearDown(() {
        for (final f in files) {
          try {
            f.deleteSync();
          } catch (_) {} // Windows may still hold the file
        }
      });

      final updated = await repo.update(
        repo.current()!,
        bannerPaths: [for (final f in files) f.path],
      );

      final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
      final form = put.data as FormData;
      // The backend takes up to 10 detailimage files per request (11 = "400
      // Unexpected file field"); the app caps itself at kMaxShopBanners.
      expect(
        form.files.map((f) => f.key),
        List.filled(kMaxShopBanners, 'detailimage'),
      );
      // What the server stored is what the app shows.
      expect(updated.bannerUrls, ['https://img/a.jpg', 'https://img/b.jpg']);
    },
  );

  testWidgets('Gallery: swipe between images, counter follows', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: ImageViewerPage(
          urls: ['https://x/1.png', 'https://x/2.png', 'https://x/3.png'],
          title: 'My Shop',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1 / 3'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  test('Registration sends every field of the API contract', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final adapter = _Adapter({
      'POST /api/auth/register-shopkeeper': {
        'success': true,
        'data': {
          'shop': {'_id': 's1'},
        },
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = adapter;
    final repo = ApiShopAccountRepository(dio, prefs);

    final files = [
      for (final n in ['aadhar', 'pan'])
        File('${Directory.systemTemp.path}/nukkad_$n.jpg')
          ..writeAsBytesSync([1, 2, 3]),
    ];
    addTearDown(() {
      for (final f in files) {
        try {
          f.deleteSync();
        } catch (_) {} // Windows may still hold the file
      }
    });

    await repo.register(
      ShopAccount(
        id: 'shop_1',
        ownerName: 'Amit Sharma',
        mobile: '8368135808',
        email: 'amit@example.com',
        shopName: 'Amit Electronics Mart',
        categoryId: 'c1',
        categoryName: 'Electronics',
        description: 'All smartphones and electronic accessories',
        openHours: '10:00 AM - 09:00 PM',
        area: 'Shop 5, Main Road',
        city: 'Patna',
        state: 'Bihar',
        pincode: '800001',
        whatsapp: '8368135808',
        gstNumber: '07AAAAA0000A1Z5',
        panNumber: 'ABCDE1234F',
        epicNumber: 'XYZ9876543',
        colorHex: '#4A90E2',
        website: 'amitelectronics.com',
        instagram: '@amitelectronics',
        latitude: 25.5941,
        longitude: 85.1376,
        createdAt: DateTime(2026),
      ),
      aadharCardPath: files[0].path,
      panCardPath: files[1].path,
    );

    final form = adapter.requests.single.data as FormData;
    expect(
      {for (final f in form.fields) f.key: f.value},
      {
        'ownerName': 'Amit Sharma',
        'mobile': '8368135808',
        'email': 'amit@example.com',
        'shopName': 'Amit Electronics Mart',
        'shopCategory': 'Electronics',
        'aboutShop': 'All smartphones and electronic accessories',
        'openingHours': '10:00 AM - 09:00 PM',
        'shopAddress': 'Shop 5, Main Road',
        'city': 'Patna',
        'state': 'Bihar',
        'pincode': '800001',
        'latitude': '25.5941',
        'longitude': '85.1376',
        'whatsAppNumber': '8368135808',
        'website': 'https://amitelectronics.com',
        'instagram': 'https://instagram.com/amitelectronics',
        'color': '#4A90E2',
        'gstNumber': '07AAAAA0000A1Z5',
        'panNumber': 'ABCDE1234F',
        'epicNumber': 'XYZ9876543',
      },
    );
    expect(form.files.map((f) => f.key), ['aadharCard', 'panCard']);
  });

  test('Shop position is read from the API (numbers or strings)', () {
    final v = ShopApi.tryParse({
      '_id': 's1',
      'name': 'Shop',
      'latitude': '25.5941',
      'longitude': 85.1376,
    })!;
    expect(v.latitude, 25.5941);
    expect(v.longitude, 85.1376);

    final geo = ShopApi.tryParse({
      '_id': 's2',
      'name': 'Shop',
      'location': {
        'coordinates': [85.1, 25.5], // GeoJSON: [lng, lat]
      },
    })!;
    expect(geo.latitude, 25.5);
    expect(geo.longitude, 85.1);

    final account = ShopAccount.fromMe({
      'user': {'phone': '9000000000'},
      'shop': {
        '_id': 's1',
        'name': 'Shop',
        'latitude': 25.5941,
        'longitude': 85.1376,
      },
    })!;
    expect(account.latitude, 25.5941);
    expect(ShopAccount.fromJson(account.toJson()).longitude, 85.1376);
    expect(ShopApi.tryParse({'_id': 's3', 'name': 'S'})!.latitude, isNull);
  });

  testWidgets('Pin location: saves the current position, explains problems', (
    tester,
  ) async {
    final fake = _FakeLocation();
    final data = ShopFormData()
      ..gstNumber.text = '07AAAAA0000A1Z5'
      ..state = 'Maharashtra';
    await tester.binding.setSurfaceSize(const Size(420, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [locationServiceProvider.overrideWithValue(fake)],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ShopLocationSection(data: data, onChanged: () {}),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pin your shop location'), findsOneWidget);

    // Blocked: a clear message + a way to the settings.
    fake.status = LocationStatus.deniedForever;
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('blocked for this app'), findsOneWidget);
    expect(find.text('Open settings'), findsOneWidget);
    expect(data.latitude, isNull);

    // Allowed: the position is saved on the form.
    fake.status = LocationStatus.granted;
    fake.point = (lat: 25.5941, lng: 85.1376);
    await tester.tap(find.text('Use my current location'));
    await tester.pumpAndSettle();
    expect(data.latitude, 25.5941);
    expect(data.longitude, 85.1376);
  });

  test(
    'Registration uploads several banners as repeated detailimage parts',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final adapter = _Adapter({
        'POST /api/auth/register-shopkeeper': {
          'success': true,
          'data': {
            'shop': {'_id': 's1'},
          },
        },
      });
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
        ..httpClientAdapter = adapter;
      final repo = ApiShopAccountRepository(dio, prefs);

      final files = [
        for (final n in ['aadhar', 'pan', 'b1', 'b2', 'b3'])
          File('${Directory.systemTemp.path}/nukkad_multi_$n.jpg')
            ..writeAsBytesSync([1, 2, 3]),
      ];
      addTearDown(() {
        for (final f in files) {
          try {
            f.deleteSync();
          } catch (_) {} // Windows may still hold the file
        }
      });

      await repo.register(
        ShopAccount(
          id: 'shop_1',
          ownerName: 'Amit Sharma',
          mobile: '8368135808',
          shopName: 'Shop',
          categoryId: 'c1',
          categoryName: 'Electronics',
          description: 'x' * 30,
          area: 'Main Road',
          city: 'Patna',
          state: 'Bihar',
          pincode: '800001',
          whatsapp: '8368135808',
          createdAt: DateTime(2026),
        ),
        aadharCardPath: files[0].path,
        panCardPath: files[1].path,
        bannerPaths: [files[2].path, files[3].path, files[4].path],
      );

      final form = adapter.requests.single.data as FormData;
      final keys = form.files.map((f) => f.key).toList();
      expect(keys.where((k) => k == 'detailimage').length, 3);
      expect(keys, containsAll(['aadharCard', 'panCard']));
    },
  );
}

class _FakeLocation implements LocationService {
  LocationStatus status = LocationStatus.granted;
  GeoPoint? point;

  @override
  Future<LocationStatus> check() async => status;

  @override
  Future<LocationStatus> request() async => status;

  @override
  Future<GeoPoint?> currentPoint() async => point;

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}
}
