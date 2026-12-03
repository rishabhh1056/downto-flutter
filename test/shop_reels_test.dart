import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/reels/data/api_reel_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/data/shop_reel_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/pages/shop_reels_page.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/providers/shop_reel_providers.dart';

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

const _reel = {
  '_id': 'r1',
  'videoUrl': 'https://res.cloudinary.com/x/video/upload/v1/nukkad_reels/a.mp4',
  'caption': 'New stock!',
  'product': {'_id': 'p1', 'name': 'iPhone 15', 'sellingPrice': 99000},
  'views': 5,
  'likesCount': 2,
  'isActive': true,
  'createdAt': '2026-12-01T08:00:00.000Z',
};

void main() {
  test('My reels are listed; upload sends video + caption + product', () async {
    final adapter = _Adapter({
      'GET /api/reels/my': {
        'success': true,
        'data': {
          'reels': [_reel, 'junk'],
          'pagination': {'pages': 1},
        },
      },
      'POST /api/reels': {
        'success': true,
        'data': {'reel': _reel},
      },
      'DELETE /api/reels/r1': {'success': true},
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = adapter;
    final repo = ApiShopReelRepository(dio);

    final list = await repo.getMyReels();
    expect(list.single.caption, 'New stock!');
    expect(list.single.productName, 'iPhone 15');
    expect(list.single.thumbnailUrl, endsWith('/a.jpg'));
    expect(list.single.likesCount, 2);

    final video = File('${Directory.systemTemp.path}/nukkad_test_reel.mp4')
      ..writeAsBytesSync([0, 1, 2, 3]);
    addTearDown(() {
      try {
        video.deleteSync();
      } catch (_) {} // Windows may still hold the file
    });
    final progress = <double>[];
    await repo.upload(
      videoPath: video.path,
      caption: ' Check it out ',
      productId: 'p1',
      onProgress: progress.add,
    );
    final post = adapter.requests.firstWhere((r) => r.method == 'POST');
    final form = post.data as FormData;
    expect(
      {for (final f in form.fields) f.key: f.value},
      {'caption': 'Check it out', 'product': 'p1'},
    );
    expect(form.files.single.key, 'video');

    await repo.delete('r1');
    expect(adapter.requests.last.method, 'DELETE');
  });

  test('Consumer reels carry the linked product', () async {
    final adapter = _Adapter({
      'GET /api/reels': {
        'success': true,
        'data': {
          'reels': [
            {
              ..._reel,
              'shop': {
                '_id': 's1',
                'name': 'Shop',
                'address': {'city': 'Pune'},
              },
            },
          ],
          'pagination': {'pages': 1},
        },
      },
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api'))
      ..httpClientAdapter = adapter;
    final r = (await ApiReelRepository(dio).getFeed()).single;
    expect(r.productId, 'p1');
    expect(r.productName, 'iPhone 15');
    expect(r.productPrice, 99000);
  });

  testWidgets('My reels page: empty state, then the uploaded reel shows', (
    tester,
  ) async {
    final repo = MockShopReelRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [shopReelRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ShopReelsPage()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('No reels yet'), findsOneWidget);

    await repo.upload(videoPath: 'x.mp4', caption: 'Diwali offer');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ShopReelsPage)),
    );
    container.invalidate(shopReelsProvider);
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Diwali offer'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
  });
}
