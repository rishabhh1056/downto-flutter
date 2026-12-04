import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/pages/edit_shop_page.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/pages/shop_banners_page.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/pages/shop_profile_page.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/pages/shop_registration_page.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/pages/shopkeeper_onboarding_page.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/dashboard/presentation/pages/shopkeeper_home_page.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/pages/shop_custom_enquiry_detail_page.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/pages/shop_inquiries_page.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/pages/shop_inquiry_detail_page.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/pages/product_form_page.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/pages/shop_products_page.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/pages/reel_upload_page.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/pages/shop_reels_page.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_shell.dart';

/// Shopkeeper access rule (used by the app router):
///  - `/shopkeeper`              -> dashboard if a shop account exists, else onboarding
///  - welcome / register pages   -> dashboard if already registered
///  - every other shopkeeper page -> onboarding if not registered
String? shopkeeperRedirect(Ref ref, GoRouterState state) {
  final path = state.uri.path;
  if (!path.startsWith(AppRoutes.shopkeeperPrefix)) return null;

  final registered = ref.read(shopAccountProvider) != null;
  final isOnboarding =
      path == AppRoutes.shopkeeperOnboarding ||
      path == AppRoutes.shopkeeperRegister;

  if (path == AppRoutes.shopkeeperHome) {
    return registered
        ? AppRoutes.shopkeeperDashboard
        : AppRoutes.shopkeeperOnboarding;
  }
  if (registered && isOnboarding) return AppRoutes.shopkeeperDashboard;
  if (!registered && !isOnboarding) return AppRoutes.shopkeeperOnboarding;
  return null;
}

/// Shopkeeper (vendor) routes. Every path lives under [AppRoutes.shopkeeperPrefix].
final List<RouteBase> shopkeeperRoutes = [
  // Entry point; always redirected (see [shopkeeperRedirect]).
  GoRoute(
    path: AppRoutes.shopkeeperHome,
    redirect: (_, _) => AppRoutes.shopkeeperDashboard,
  ),

  // Onboarding + registration (no bottom navigation)
  GoRoute(
    path: AppRoutes.shopkeeperOnboarding,
    builder: (_, _) => const ShopkeeperOnboardingPage(),
  ),
  GoRoute(
    path: AppRoutes.shopkeeperRegister,
    builder: (_, _) => const ShopRegistrationPage(),
  ),

  // Tabs: Dashboard | Products | Inquiries | My Shop
  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => ShopkeeperShell(navigationShell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.shopkeeperDashboard,
            builder: (_, _) => const ShopkeeperHomePage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.shopkeeperProducts,
            builder: (_, _) => const ShopProductsPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.shopkeeperInquiries,
            builder: (_, _) => const ShopInquiriesPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.shopkeeperShop,
            builder: (_, _) => const ShopProfilePage(),
          ),
        ],
      ),
    ],
  ),

  // Secondary screens
  GoRoute(
    path: AppRoutes.shopkeeperAddProduct,
    builder: (_, _) => const ProductFormPage(),
  ),
  GoRoute(
    path: '${AppRoutes.shopkeeperPrefix}/product/:id/edit',
    builder: (_, state) =>
        ProductFormPage(productId: state.pathParameters['id']),
  ),
  GoRoute(
    path: '${AppRoutes.shopkeeperPrefix}/inquiry/:id',
    builder: (_, state) =>
        ShopInquiryDetailPage(inquiryId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: '${AppRoutes.shopkeeperPrefix}/custom-enquiry/:id',
    builder: (_, state) =>
        ShopCustomEnquiryDetailPage(enquiryId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.shopkeeperEditShop,
    builder: (_, _) => const EditShopPage(),
  ),
  GoRoute(
    path: AppRoutes.shopkeeperBanners,
    builder: (_, _) => const ShopBannersPage(),
  ),
  GoRoute(
    path: AppRoutes.shopkeeperReels,
    builder: (_, _) => const ShopReelsPage(),
  ),
  GoRoute(
    path: AppRoutes.shopkeeperReelUpload,
    builder: (_, _) => const ReelUploadPage(),
  ),
];
