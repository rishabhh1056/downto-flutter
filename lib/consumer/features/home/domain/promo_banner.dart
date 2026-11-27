/// Where a banner tap should lead. Kept as data so the backend can drive it.
enum BannerTargetType { category, vendor, product, referral, none }

class PromoBanner {
  final String id;
  final String imageUrl;
  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final BannerTargetType targetType;
  final String? targetId;

  const PromoBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.targetType = BannerTargetType.none,
    this.targetId,
  });
}
