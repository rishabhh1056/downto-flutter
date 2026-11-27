import 'package:nukkad_mart/core/mock/mock_images.dart';
import 'package:nukkad_mart/consumer/features/home/domain/promo_banner.dart';

/// MOCK DATA — static promotional banners.
class BannerMockData {
  BannerMockData._();

  static final List<PromoBanner> banners = [
    PromoBanner(
      id: 'b_local_shops',
      imageUrl: MockImages.banner('1472851294608-062f824d29cc'),
      title: 'Trusted shops near you',
      subtitle: 'Discover verified local vendors and enquire directly',
      ctaLabel: 'Explore shops',
      targetType: BannerTargetType.vendor,
      targetId: 'v_balaji',
    ),
    PromoBanner(
      id: 'b_fashion',
      imageUrl: MockImages.banner('1441986300917-64674bd600d8'),
      title: 'Festive fashion edit',
      subtitle: 'Ethnic wear, footwear & accessories from local stores',
      ctaLabel: 'Shop fashion',
      targetType: BannerTargetType.category,
      targetId: 'fashion',
    ),
    PromoBanner(
      id: 'b_grocery',
      imageUrl: MockImages.banner('1604719312566-8912e9227c6a'),
      title: 'Daily essentials, bulk prices',
      subtitle: 'Staples, spices and tea from your neighbourhood kirana',
      ctaLabel: 'View grocery',
      targetType: BannerTargetType.category,
      targetId: 'grocery',
    ),
    PromoBanner(
      id: 'b_referral',
      imageUrl: MockImages.banner('1600880292203-757bb62b4baf'),
      title: 'Invite friends to Nukkad Mart',
      subtitle: 'Referral program launching soon',
      ctaLabel: 'Learn more',
      targetType: BannerTargetType.referral,
    ),
  ];
}
