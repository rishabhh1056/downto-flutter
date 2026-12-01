import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/home/data/banner_repository.dart';
import 'package:nukkad_mart/consumer/features/home/domain/promo_banner.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';

/// Real backend implementation of [BannerRepository]: `GET /banners`.
/// A banner is an image plus an optional `link` (opened when tapped); the
/// API has no title / subtitle, so the image carries the message.
class ApiBannerRepository implements BannerRepository {
  final Dio _dio;

  const ApiBannerRepository(this._dio);

  @override
  Future<List<PromoBanner>> getHomeBanners() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/banners');
      final data = res.data?['data'];
      final list = data is Map ? (data['banners'] as List? ?? const []) : [];
      return [
        for (final b in list.whereType<Map>())
          if (b['isActive'] != false) ?_parse(Map<String, dynamic>.from(b)),
      ];
    } catch (e) {
      throw apiError(e);
    }
  }

  /// Null for an unusable banner (no id / no http(s) image).
  static PromoBanner? _parse(Map<String, dynamic> json) {
    final id = json['_id']?.toString() ?? '';
    final image = json['image']?.toString() ?? '';
    if (id.isEmpty || !image.startsWith('http')) return null;
    // A banner belongs to a shop (`shop` object, or just its id): tapping it
    // opens that shop. `link` is only a fallback for banners without a shop.
    final rawShop = json['shop'];
    final shopId = rawShop is Map
        ? rawShop['_id']?.toString() ?? ''
        : (rawShop?.toString() ?? '');
    final link = json['link']?.toString().trim() ?? '';
    return PromoBanner(
      id: id,
      imageUrl: image,
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString(),
      ctaLabel: shopId.isEmpty ? null : 'Visit shop',
      targetType: shopId.isEmpty
          ? BannerTargetType.none
          : BannerTargetType.vendor,
      targetId: shopId.isEmpty ? null : shopId,
      linkUrl: shopId.isEmpty && link.isNotEmpty ? link : null,
    );
  }
}
