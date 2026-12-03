import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/home/data/banner_repository.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/providers/home_provider.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_catalog.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/data/inquiry_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/providers/inquiry_providers.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/consumer/features/reels/data/reel_repository.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/providers/reel_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/wishlist/data/wishlist_repository.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/data/shop_account_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/data/shop_inquiry_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/data/shop_reel_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/providers/shop_reel_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/products/data/shop_product_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/providers/shop_product_providers.dart';

const testCustomer = CustomerProfile(
  name: 'Rohit Sharma',
  mobile: '9876500000',
  email: 'rohit.sharma@example.com',
  city: 'Jaipur',
  pincode: '302001',
);

/// SharedPreferences values for a signed-in customer (skips the OTP flow).
Map<String, Object> signedInPrefs([Map<String, Object> extra = const {}]) => {
  PrefKeys.customerAccounts: jsonEncode({
    testCustomer.mobile: testCustomer.toJson(),
  }),
  PrefKeys.customerSession: testCustomer.mobile,
  ...extra,
};

/// Same number is ALSO signed in as a shopkeeper (token for that role), so the
/// Shopkeeper dashboard opens without another OTP.
Map<String, Object> signedInAsBothPrefs([
  Map<String, Object> extra = const {},
]) => signedInPrefs({PrefKeys.shopkeeperToken: 'test-shop-token', ...extra});

/// Offline mock repositories so widget tests never hit the live API.
List<Override> mockRepoOverrides({
  List<CustomEnquiry>? customEnquiries,
  List<Category>? catalog,
}) => [
  catalogProvider.overrideWith(
    (ref) async => catalog ?? CategoryCatalog.categories,
  ),
  categoryRepositoryProvider.overrideWith(
    (ref) => const MockCategoryRepository(),
  ),
  vendorRepositoryProvider.overrideWith((ref) => const MockVendorRepository()),
  bannerRepositoryProvider.overrideWith((ref) => const MockBannerRepository()),
  reelRepositoryProvider.overrideWith((ref) => const MockReelRepository()),
  shopReelRepositoryProvider.overrideWith((ref) => MockShopReelRepository()),
  customEnquiryRepositoryProvider.overrideWith(
    (ref) => MockCustomEnquiryRepository(customEnquiries),
  ),
  productRepositoryProvider.overrideWith(
    (ref) => const MockProductRepository(),
  ),
  inquiryRepositoryProvider.overrideWith(
    (ref) => MockInquiryRepository(
      ref.watch(productRepositoryProvider),
      ref.watch(vendorRepositoryProvider),
    ),
  ),
  wishlistRepositoryProvider.overrideWith(
    (ref) => LocalWishlistRepository(ref.watch(sharedPreferencesProvider)),
  ),
  shopAccountRepositoryProvider.overrideWith(
    (ref) => LocalShopAccountRepository(ref.watch(sharedPreferencesProvider)),
  ),
  shopInquiryRepositoryProvider.overrideWith(
    (ref) => MockShopInquiryRepository(
      categoryId: ref.watch(shopAccountProvider)?.categoryId ?? '',
    ),
  ),
  shopProductRepositoryProvider.overrideWith(
    (ref) => MockShopProductRepository(
      categoryId: ref.watch(shopAccountProvider)?.categoryId ?? '',
    ),
  ),
];
