/// A short vertical video posted by a shop.
class Reel {
  final String id;
  final String videoUrl;

  /// Shown while the video loads or if it fails.
  final String posterUrl;
  final String caption;

  // Shop summary (denormalised like list APIs usually return it).
  final String vendorId;
  final String vendorName;
  final String vendorCategory;
  final String vendorCity;
  final bool vendorVerified;

  /// Optional product featured in the reel.
  final String? productId;
  final String? productName;
  final double? productPrice;

  final int likesCount;
  final int views;

  const Reel({
    required this.id,
    required this.videoUrl,
    required this.posterUrl,
    required this.caption,
    required this.vendorId,
    required this.vendorName,
    required this.vendorCategory,
    required this.vendorCity,
    this.vendorVerified = false,
    this.productId,
    this.productName,
    this.productPrice,
    this.likesCount = 0,
    this.views = 0,
  });
}
