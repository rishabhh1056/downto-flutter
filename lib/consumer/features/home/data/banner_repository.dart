import 'package:nukkad_mart/consumer/features/home/domain/promo_banner.dart';
import 'banner_mock_data.dart';

abstract class BannerRepository {
  Future<List<PromoBanner>> getHomeBanners();
}

class MockBannerRepository implements BannerRepository {
  const MockBannerRepository();

  @override
  Future<List<PromoBanner>> getHomeBanners() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return BannerMockData.banners;
  }
}
