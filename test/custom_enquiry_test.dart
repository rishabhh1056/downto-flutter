import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/pages/my_inquiries_page.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_repository.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/pages/shop_inquiries_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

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

const _enquiry = {
  '_id': 'c1',
  'consumer': {
    '_id': 'u1',
    'name': 'Priya Sharma',
    'phone': '9876543210',
    'city': 'Patna',
  },
  'category': {'_id': 'cat1', 'name': 'Electronics'},
  'subcategory': {'_id': 'sub1', 'name': 'Smartphones'},
  'message': 'Mujhe iPhone 15 Pro chahiye',
  'image': 'https://res.cloudinary.com/x/image/upload/v1/photo.jpg',
  'video': 'https://res.cloudinary.com/x/video/upload/v1/video.mp4',
  'status': 'open',
  'createdAt': '2026-12-02T08:00:00.000Z',
};

void main() {
  test('Custom enquiries: list, post (multipart), status, delete', () async {
    final adapter = _Adapter({
      'GET /api/custom-enquiries': {
        'success': true,
        'data': {
          'customEnquiries': [_enquiry, 'junk'],
          'pagination': {'pages': 1},
        },
      },
      'POST /api/custom-enquiries': {
        'success': true,
        'data': {'customEnquiry': _enquiry, 'matchedShopsCount': 2},
      },
      'PUT /api/custom-enquiries/c1/status': {'success': true},
      'DELETE /api/custom-enquiries/c1': {'success': true},
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = adapter;
    final repo = ApiCustomEnquiryRepository(dio);

    final list = await repo.list();
    final e = list.single;
    expect(e.consumerName, 'Priya Sharma');
    expect(e.categoryLabel, 'Electronics › Smartphones');
    expect(e.hasImage && e.hasVideo, isTrue);
    expect(e.videoThumbnailUrl, endsWith('/video.jpg'));
    expect(e.status, CustomEnquiryStatus.open);

    final photo = File('${Directory.systemTemp.path}/nukkad_ce_photo.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    addTearDown(() {
      try {
        photo.deleteSync();
      } catch (_) {} // Windows may still hold the file
    });
    final result = await repo.create(
      categoryId: 'cat1',
      subcategoryId: 'sub1',
      message: '  Mujhe iPhone chahiye  ',
      imagePath: photo.path,
    );
    expect(result.matchedShops, 2);
    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    final form = post.data as FormData;
    expect(
      {for (final f in form.fields) f.key: f.value},
      {
        'category': 'cat1',
        'subcategory': 'sub1',
        'message': 'Mujhe iPhone chahiye',
      },
    );
    expect(form.files.map((f) => f.key), ['image']); // no video attached

    await repo.updateStatus('c1', CustomEnquiryStatus.responded);
    final put = adapter.requests.firstWhere((r) => r.method == 'PUT');
    expect(put.data, {'status': 'responded'});
    await repo.delete('c1');
    expect(adapter.requests.last.method, 'DELETE');
  });

  CustomEnquiry sample() =>
      CustomEnquiry.fromApi(Map<String, dynamic>.from(_enquiry));

  testWidgets('My Inquiries has the Custom enquiry button + banner', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(signedInPrefs());
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...mockRepoOverrides(),
        ],
        child: const MaterialApp(home: MyInquiriesPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Custom enquiry'), findsOneWidget); // app bar button
    expect(find.text('Can\'t find a product?'), findsOneWidget); // banner
  });

  testWidgets('Shop Inquiries: custom enquiries are a highlighted section', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(signedInAsBothPrefs());
    final prefs = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          ...mockRepoOverrides(customEnquiries: [sample()]),
        ],
        child: const MaterialApp(home: ShopInquiriesPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Custom enquiries'), findsOneWidget);
    expect(find.text('1 new'), findsOneWidget);
    expect(find.text('Electronics › Smartphones'), findsOneWidget);
    expect(find.text('Mujhe iPhone 15 Pro chahiye'), findsOneWidget);
    // Normal product inquiries still follow below.
    expect(find.text('Product inquiries'), findsOneWidget);
  });
}
