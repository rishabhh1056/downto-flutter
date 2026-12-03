/// A reel (short video) uploaded by the shop.
class ShopReel {
  final String id;
  final String videoUrl;

  /// Still frame of the video (Cloudinary), empty when unknown.
  final String thumbnailUrl;
  final String caption;

  /// Product the reel is about (optional).
  final String? productId;
  final String? productName;
  final int views;
  final int likesCount;
  final bool isActive;
  final DateTime createdAt;

  const ShopReel({
    required this.id,
    required this.videoUrl,
    this.thumbnailUrl = '',
    this.caption = '',
    this.productId,
    this.productName,
    this.views = 0,
    this.likesCount = 0,
    this.isActive = true,
    required this.createdAt,
  });

  /// Parses one entry of `GET /reels/my` / the `POST /reels` response.
  factory ShopReel.fromApi(Map<String, dynamic> json) {
    String s(Object? v) => v?.toString() ?? '';
    final video = s(json['videoUrl']);
    final product = json['product'];
    final productId = product is Map ? s(product['_id']) : s(product);
    return ShopReel(
      id: s(json['_id']),
      videoUrl: video,
      thumbnailUrl: _thumbnail(video),
      caption: s(json['caption']).trim(),
      productId: productId.isEmpty ? null : productId,
      productName: product is Map && s(product['name']).isNotEmpty
          ? s(product['name'])
          : null,
      views: (json['views'] as num?)?.toInt() ?? 0,
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      isActive: json['isActive'] != false,
      createdAt:
          DateTime.tryParse(s(json['createdAt']))?.toLocal() ?? DateTime.now(),
    );
  }

  /// Cloudinary serves a still frame when a video URL ends in `.jpg`.
  static String _thumbnail(String videoUrl) {
    if (!videoUrl.contains('res.cloudinary.com') ||
        !videoUrl.contains('/video/upload/')) {
      return '';
    }
    final dot = videoUrl.lastIndexOf('.');
    return dot < 0 ? '' : '${videoUrl.substring(0, dot)}.jpg';
  }
}
