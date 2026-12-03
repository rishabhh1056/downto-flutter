import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/domain/shop_reel.dart';

/// Reels of the signed-in shop.
abstract class ShopReelRepository {
  Future<List<ShopReel>> getMyReels();

  /// Uploads a video. [onProgress] gets 0.0 - 1.0 while the file is sent.
  Future<ShopReel> upload({
    required String videoPath,
    String caption = '',
    String? productId,
    void Function(double progress)? onProgress,
  });

  Future<void> delete(String id);
}

/// Real backend (shopkeeper token):
///  - `GET    /reels/my`      reels uploaded by this shop
///  - `POST   /reels`         multipart: video, caption, product
///  - `DELETE /reels/:id`
class ApiShopReelRepository implements ShopReelRepository {
  final Dio _dio;

  const ApiShopReelRepository(this._dio);

  @override
  Future<List<ShopReel>> getMyReels() async {
    final all = <ShopReel>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/reels/my',
          queryParameters: {'page': page, 'limit': 20},
        );
        final data = res.data?['data'];
        final list = data is Map ? (data['reels'] as List? ?? const []) : [];
        for (final j in list.whereType<Map>()) {
          try {
            all.add(ShopReel.fromApi(Map<String, dynamic>.from(j)));
          } catch (_) {}
        }
        pages = data is Map
            ? (data['pagination']?['pages'] as num?)?.toInt() ?? 1
            : 1;
        page++;
      } while (page <= pages && page <= 20);
    } catch (e) {
      throw apiError(e);
    }
    return all..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ShopReel> upload({
    required String videoPath,
    String caption = '',
    String? productId,
    void Function(double progress)? onProgress,
  }) async {
    try {
      final form = FormData.fromMap({
        'video': await MultipartFile.fromFile(
          videoPath,
          filename: videoPath.split(RegExp(r'[\\/]')).last,
        ),
        if (caption.trim().isNotEmpty) 'caption': caption.trim(),
        if (productId != null && productId.isNotEmpty) 'product': productId,
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/reels',
        data: form,
        // A video is big and the server processes it before answering.
        options: Options(
          sendTimeout: const Duration(minutes: 10),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not upload the reel.',
        );
      }
      final data = res.data?['data'];
      final json = data is Map ? (data['reel'] ?? data) : null;
      return json is Map && json['_id'] != null
          ? ShopReel.fromApi(Map<String, dynamic>.from(json))
          : ShopReel(
              id: 'new_${DateTime.now().millisecondsSinceEpoch}',
              videoUrl: '',
              caption: caption.trim(),
              productId: productId,
              createdAt: DateTime.now(),
            );
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>('/reels/$id');
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not delete the reel.',
        );
      }
    } catch (e) {
      throw apiError(e);
    }
  }
}

/// MOCK — in memory (tests).
class MockShopReelRepository implements ShopReelRepository {
  final List<ShopReel> _store = [];

  @override
  Future<List<ShopReel>> getMyReels() async => [..._store];

  @override
  Future<ShopReel> upload({
    required String videoPath,
    String caption = '',
    String? productId,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1);
    final reel = ShopReel(
      id: 'r${_store.length + 1}',
      videoUrl: 'https://example.test/reel.mp4',
      caption: caption.trim(),
      productId: productId,
      createdAt: DateTime.now(),
    );
    _store.insert(0, reel);
    return reel;
  }

  @override
  Future<void> delete(String id) async => _store.removeWhere((r) => r.id == id);
}
