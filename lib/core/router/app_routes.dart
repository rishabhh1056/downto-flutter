/// All route paths in one place. Navigate with these helpers, never with
/// hand-written strings.
class AppRoutes {
  AppRoutes._();

  // ================= Shopkeeper (lib/shopkeeper) =================
  // Every shopkeeper route starts with this prefix.
  static const String shopkeeperPrefix = '/shopkeeper';

  /// Entry point used by the toggle: redirects to the dashboard when a shop
  /// account exists, otherwise to onboarding.
  static const String shopkeeperHome = shopkeeperPrefix;
  static const String shopkeeperOnboarding = '$shopkeeperPrefix/welcome';
  static const String shopkeeperRegister = '$shopkeeperPrefix/register';

  // Shopkeeper bottom tabs
  static const String shopkeeperDashboard = '$shopkeeperPrefix/dashboard';
  static const String shopkeeperProducts = '$shopkeeperPrefix/products';
  static const String shopkeeperInquiries = '$shopkeeperPrefix/inquiries';
  static const String shopkeeperShop = '$shopkeeperPrefix/shop';

  static const String shopkeeperAddProduct = '$shopkeeperPrefix/product/new';
  static const String shopkeeperEditShop = '$shopkeeperPrefix/shop-edit';
  static const String shopkeeperBanners = '$shopkeeperPrefix/banners';
  static const String shopkeeperReels = '$shopkeeperPrefix/reels';
  static const String shopkeeperReelUpload = '$shopkeeperPrefix/reels/new';
  static String shopkeeperEditProduct(String id) =>
      '$shopkeeperPrefix/product/$id/edit';
  static String shopkeeperInquiryDetail(String id) =>
      '$shopkeeperPrefix/inquiry/$id';

  // ================= Consumer (lib/consumer) =================
  // Sign-in flow: Send OTP -> Verify OTP -> Register (new numbers only)
  static const String login = '/login';
  static const String verifyOtp = '/login/verify';
  static const String register = '/register';

  // Bottom-navigation tabs
  static const String home = '/home';
  static const String categories = '/categories';
  static const String wishlist = '/wishlist';
  static const String inquiries = '/inquiries';
  static const String profile = '/profile';

  // Secondary screens (open above the bottom navigation)
  static const String search = '/search';
  static const String products = '/products';
  static const String referral = '/referral';
  static const String editProfile = '/edit-profile';
  static const String shops = '/shops';
  static const String reels = '/reels';

  /// Custom enquiries ("I am looking for this product"): list, new, detail.
  static const String customEnquiries = '/custom-enquiries';
  static const String customEnquiryNew = '/custom-enquiries/new';
  static String customEnquiryDetail(String id) => '/custom-enquiries/$id';

  // Shopkeeper: custom enquiries routed to the shop.
  static String shopkeeperCustomEnquiry(String id) =>
      '/shopkeeper/custom-enquiry/$id';

  /// Old "cart" link: the Inquiry Bag is the wishlist tab.
  static const String cart = '/cart';

  /// One number can be consumer AND shopkeeper; opening the other dashboard
  /// first verifies the number for that role (OTP) on this screen.
  static const String switchRolePath = '/switch-role';
  static String switchRole(String role) =>
      Uri(path: switchRolePath, queryParameters: {'to': role}).toString();

  static String productDetail(String id) => '/product/$id';
  static String enquire(String productId) => '/product/$productId/enquire';

  /// Shop page; [subcategoryId] pre-selects that product section.
  /// Reels of one shop only.
  static String shopReels(String vendorId) =>
      Uri(path: reels, queryParameters: {'shop': vendorId}).toString();

  static String vendor(String id, {String? subcategoryId}) => Uri(
    path: '/vendor/$id',
    queryParameters: subcategoryId == null ? null : {'sub': subcategoryId},
  ).toString();

  /// Shop listing: all shops, or the shops of one category (and subcategory).
  static String shopList({String? categoryId, String? subcategoryId}) {
    final params = <String, String>{
      'category': ?categoryId,
      'sub': ?subcategoryId,
    };
    return Uri(
      path: shops,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  static String inquiryDetail(String id) => '/inquiry/$id';
  static String info(InfoPageType type) => '/info/${type.name}';

  /// Product listing; every argument is optional.
  static String productList({
    String? categoryId,
    String? subcategoryId,
    String? vendorId,
    String? title,
  }) {
    final params = <String, String>{
      'category': ?categoryId,
      'sub': ?subcategoryId,
      'vendor': ?vendorId,
      'title': ?title,
    };
    return Uri(
      path: products,
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }
}

/// Simple informational / not-yet-built screens.
enum InfoPageType {
  notifications('Notifications'),
  earnings('My Earnings'),
  wallet('Wallet'),
  settings('Settings'),
  about('About Us'),
  privacy('Privacy Policy'),
  terms('Terms & Conditions');

  final String title;
  const InfoPageType(this.title);
}
