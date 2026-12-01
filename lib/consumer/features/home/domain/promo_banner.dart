/// Where a banner tap should lead. Kept as data so the backend can drive it.
enum BannerTargetType { category, vendor, product, referral, none }

class PromoBanner {
  final String id;
  final String imageUrl;

  /// Empty for image-only banners (the backend sends no text).
  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final BannerTargetType targetType;
  final String? targetId;

  /// Link from the backend, opened when the banner is tapped (web URL or an
  /// in-app path such as `/shops`).
  final String? linkUrl;

  const PromoBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.targetType = BannerTargetType.none,
    this.targetId,
    this.linkUrl,
  });
}
