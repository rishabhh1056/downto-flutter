import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/reels/data/reel_repository.dart';
import 'package:nukkad_mart/consumer/features/reels/domain/reel.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';

/// Real backend implementation of [ReelRepository]:
/// `GET /reels?page=&limit=` (feed, newest first).
///
/// There is no per-shop reels endpoint yet, so a shop's reels are the feed
/// filtered by shop id.
class ApiReelRepository implements ReelRepository {
  final Dio _dio;

  const ApiReelRepository(this._dio);

  Future<List<Reel>> _fetchAll() async {
    final reels = <Reel>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/reels',
          queryParameters: {'page': page, 'limit': 20},
        );
        final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
        for (final r in (data['reels'] as List? ?? const [])) {
          final reel = _reel(r as Map<String, dynamic>);
          if (reel != null) reels.add(reel);
        }
        pages = (data['pagination']?['pages'] as num?)?.toInt() ?? 1;
        page++;
      } while (page <= pages && page <= 10);
    } catch (e) {
      throw apiError(e);
    }
    return reels;
  }

  @override
  Future<List<Reel>> getFeed() => _fetchAll();

  @override
  Future<List<Reel>> getVendorReels(String vendorId) async =>
      (await _fetchAll()).where((r) => r.vendorId == vendorId).toList();

  static Reel? _reel(Map<String, dynamic> json) {
    final videoUrl = json['videoUrl'] as String? ?? '';
    if (videoUrl.isEmpty || json['isActive'] == false) return null;
    final shop = json['shop'] as Map<String, dynamic>? ?? const {};
    final address = shop['address'] as Map<String, dynamic>? ?? const {};
    return Reel(
      id: json['_id'] as String,
      videoUrl: videoUrl,
      posterUrl: _poster(videoUrl),
      caption: (json['caption'] as String? ?? '').trim(),
      vendorId: shop['_id'] as String? ?? '',
      vendorName: shop['name'] as String? ?? '',
      vendorCategory: '',
      vendorCity: address['city'] as String? ?? '',
      // Product the shop linked to the reel (when the API sends it).
      productId: _productId(json['product']),
      productName: json['product'] is Map
          ? (json['product'] as Map)['name']?.toString()
          : null,
      productPrice: json['product'] is Map
          ? ((json['product'] as Map)['sellingPrice'] as num?)?.toDouble()
          : null,
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      views: (json['views'] as num?)?.toInt() ?? 0,
    );
  }

  /// Cloudinary serves a still frame when a video URL ends in `.jpg`.
  static String _poster(String videoUrl) {
    if (!videoUrl.contains('res.cloudinary.com') ||
        !videoUrl.contains('/video/upload/')) {
      return '';
    }
    final dot = videoUrl.lastIndexOf('.');
    return dot < 0 ? '' : '${videoUrl.substring(0, dot)}.jpg';
  }
}

String? _productId(Object? product) {
  final id = product is Map ? product['_id']?.toString() : product?.toString();
  return id == null || id.isEmpty ? null : id;
}
