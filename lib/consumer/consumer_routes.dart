import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/pages/register_page.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/pages/send_otp_page.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/pages/categories_page.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/pages/home_page.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/pages/inquiry_detail_page.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/pages/inquiry_form_page.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/pages/my_inquiries_page.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/pages/product_detail_page.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/pages/product_listing_page.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/pages/profile_page.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/pages/reels_page.dart';
import 'package:nukkad_mart/consumer/features/referrals/presentation/pages/referral_dashboard_page.dart';
import 'package:nukkad_mart/consumer/features/search/presentation/pages/search_page.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/pages/vendor_profile_page.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:nukkad_mart/core/widgets/placeholder_page.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/consumer/consumer_shell.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/pages/vendor_list_page.dart';

/// Sign-in rule (used by the app router for every route):
///  - signed out -> only Send OTP; Verify OTP once an OTP was sent;
///    Register once a new number is verified. Anything else -> Send OTP.
///  - signed in  -> sign-in screens redirect to Home.
String? consumerAuthRedirect(Ref ref, GoRouterState state) {
  final path = state.uri.path;
  final auth = ref.read(authProvider);
  final inAuthFlow =
      path == AppRoutes.login ||
      path == AppRoutes.verifyOtp ||
      path == AppRoutes.register;

  if (auth.isSignedIn) return inAuthFlow ? AppRoutes.home : null;
  if (path == AppRoutes.login) return null;
  if (path == AppRoutes.verifyOtp && auth.otpMobile != null) return null;
  if (path == AppRoutes.register && auth.verifiedMobile != null) return null;
  return AppRoutes.login;
}

/// Consumer (customer) dashboard routes. Tabs live in [ConsumerShell];
/// secondary screens open above the bottom navigation.
final List<RouteBase> consumerRoutes = [
  // Sign-in flow (no bottom navigation)
  GoRoute(path: AppRoutes.login, builder: (_, _) => const SendOtpPage()),
  GoRoute(path: AppRoutes.verifyOtp, builder: (_, _) => const VerifyOtpPage()),
  GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterPage()),

  StatefulShellRoute.indexedStack(
    builder: (context, state, shell) => ConsumerShell(navigationShell: shell),
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.home, builder: (_, _) => const HomePage()),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.categories,
            builder: (_, _) => const CategoriesPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.wishlist,
            builder: (_, _) => const WishlistPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.inquiries,
            builder: (_, _) => const MyInquiriesPage(),
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: AppRoutes.profile,
            builder: (_, _) => const ProfilePage(),
          ),
        ],
      ),
    ],
  ),

  // Secondary screens (full screen, above the bottom navigation)
  GoRoute(path: AppRoutes.search, builder: (_, _) => const SearchPage()),
  GoRoute(
    path: AppRoutes.products,
    builder: (_, state) {
      final q = state.uri.queryParameters;
      return ProductListingPage(
        categoryId: q['category'],
        subcategoryId: q['sub'],
        vendorId: q['vendor'],
        title: q['title'],
      );
    },
  ),
  GoRoute(
    path: '/product/:id',
    builder: (_, state) =>
        ProductDetailPage(productId: state.pathParameters['id']!),
    routes: [
      GoRoute(
        path: 'enquire',
        builder: (_, state) =>
            InquiryFormPage(productId: state.pathParameters['id']!),
      ),
    ],
  ),
  GoRoute(
    path: '/vendor/:id',
    builder: (_, state) => VendorProfilePage(
      vendorId: state.pathParameters['id']!,
      initialSubcategoryId: state.uri.queryParameters['sub'],
    ),
  ),
  GoRoute(
    path: '/inquiry/:id',
    builder: (_, state) =>
        InquiryDetailPage(inquiryId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.reels,
    builder: (_, state) =>
        ReelsPage(vendorId: state.uri.queryParameters['shop']),
  ),
  GoRoute(
    path: AppRoutes.shops,
    builder: (_, state) => VendorListPage(
      categoryId: state.uri.queryParameters['category'],
      subcategoryId: state.uri.queryParameters['sub'],
    ),
  ),
  GoRoute(
    path: AppRoutes.referral,
    builder: (_, _) => const ReferralDashboardPage(),
  ),
  GoRoute(
    path: AppRoutes.editProfile,
    builder: (_, _) => const EditProfilePage(),
  ),
  GoRoute(
    path: '/info/:type',
    builder: (_, state) {
      final type = InfoPageType.values
          .asNameMap()[state.pathParameters['type']];
      return PlaceholderPage(
        title: type?.title ?? 'Information',
        icon: _infoIcon(type),
        illustration: type == InfoPageType.about
            ? const AppLogo(height: 56)
            : null,
        message: _infoMessage(type),
      );
    },
  ),
];

IconData _infoIcon(InfoPageType? type) => switch (type) {
  InfoPageType.notifications => Icons.notifications_none_rounded,
  InfoPageType.earnings => Icons.trending_up_rounded,
  InfoPageType.wallet => Icons.account_balance_wallet_outlined,
  InfoPageType.settings => Icons.settings_outlined,
  InfoPageType.about => Icons.storefront_outlined,
  InfoPageType.privacy => Icons.privacy_tip_outlined,
  InfoPageType.terms => Icons.description_outlined,
  null => Icons.info_outline_rounded,
};

String _infoMessage(InfoPageType? type) => switch (type) {
  InfoPageType.notifications =>
    'You\'re all caught up. Updates on your inquiries will appear here.',
  InfoPageType.earnings =>
    'Referral earnings will be available when the referral program launches.',
  InfoPageType.wallet =>
    'Your wallet will be available when the referral program launches.',
  InfoPageType.settings => 'App settings are coming soon.',
  InfoPageType.about =>
    'Nukkad Mart helps you discover products from trusted local vendors and connect with them directly.',
  InfoPageType.privacy =>
    'Our privacy policy will be published here before launch.',
  InfoPageType.terms =>
    'Terms & conditions will be published here before launch.',
  null => 'This page is coming soon.',
};
