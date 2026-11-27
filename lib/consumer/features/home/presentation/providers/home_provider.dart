import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/home/data/banner_repository.dart';
import 'package:nukkad_mart/consumer/features/home/domain/promo_banner.dart';

final bannerRepositoryProvider = Provider<BannerRepository>(
  (ref) => const MockBannerRepository(),
);

/// Shops of one category, shown as a section on Home.
class CategoryShops {
  final Category category;
  final List<Vendor> shops;

  const CategoryShops({required this.category, required this.shops});
}

/// Home is shop-first: customers pick a category, then a shop, and only
/// then see products (inside the shop, grouped by subcategory).
class HomeData {
  final List<PromoBanner> banners;
  final List<Category> categories;
  final List<Vendor> featuredVendors;

  /// Categories (catalogue order) that have at least one shop.
  final List<CategoryShops> shopsByCategory;

  const HomeData({
    required this.banners,
    required this.categories,
    required this.featuredVendors,
    required this.shopsByCategory,
  });
}

/// Loads every home section in parallel.
final homeProvider = FutureProvider<HomeData>((ref) async {
  final bannersF = ref.watch(bannerRepositoryProvider).getHomeBanners();
  final categoriesF = ref.watch(categoriesProvider.future);
  final featuredF = ref.watch(featuredVendorsProvider.future);
  final vendorsF = ref.watch(vendorsProvider.future);

  final categories = await categoriesF;
  final vendors = await vendorsF;

  return HomeData(
    banners: await bannersF,
    categories: categories,
    featuredVendors: await featuredF,
    shopsByCategory: [
      for (final c in categories)
        if (vendors.any((v) => v.categoryId == c.id))
          CategoryShops(
            category: c,
            shops: vendors.where((v) => v.categoryId == c.id).toList(),
          ),
    ],
  );
});
