import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/app_header.dart';
import 'package:nukkad_mart/core/widgets/banner_carousel.dart';
import 'package:nukkad_mart/core/widgets/section_heading.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/widgets/category_tile.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/vendor_card.dart';
import 'package:nukkad_mart/consumer/features/home/domain/promo_banner.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/providers/home_provider.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/widgets/explore_bento.dart';
import 'package:nukkad_mart/consumer/features/home/presentation/widgets/quick_actions.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  /// Signed-in user's city; falls back to the default until location is built.
  static String _city(WidgetRef ref) {
    final city = ref.watch(authProvider.select((s) => s.user?.city)) ?? '';
    return city.isEmpty ? AppConstants.defaultLocation : city;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);

    final header = AppHeader(
      mode: AppMode.consumer,
      title: _city(ref),
      subtitle: 'Showing shops near you',
      onTitleTap: () => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Location selection is coming soon')),
        ),
      onCartTap: () => context.go(AppRoutes.wishlist),
      cartCount: ref.watch(wishlistCountProvider),
      onNotificationsTap: () =>
          context.push(AppRoutes.info(InfoPageType.notifications)),
      onProfileTap: () => context.go(AppRoutes.profile),
      onReelsTap: () => context.push(AppRoutes.reels),
      onSearchTap: () => context.push(AppRoutes.search),
    );

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(homeProvider.future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: header),
            ...home.when(
              skipLoadingOnReload: true,
              data: (data) => _homeSlivers(context, data),
              loading: () => const [SliverToBoxAdapter(child: HomeSkeleton())],
              error: (_, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(
                    onRetry: () => ref.invalidate(homeProvider),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openBanner(BuildContext context, PromoBanner banner) {
    final link = banner.linkUrl;
    if (link != null) {
      // In-app path (e.g. /shops) or a web link.
      if (link.startsWith('/')) {
        context.push(link);
      } else {
        ContactLauncher.website(context, link);
      }
      return;
    }
    final id = banner.targetId;
    switch (banner.targetType) {
      case BannerTargetType.category when id != null:
        context.push(AppRoutes.shopList(categoryId: id));
      case BannerTargetType.vendor when id != null:
        context.push(AppRoutes.vendor(id));
      case BannerTargetType.product when id != null:
        context.push(AppRoutes.productDetail(id));
      case BannerTargetType.referral:
        context.push(AppRoutes.referral);
      default:
        break;
    }
  }

  List<Widget> _homeSlivers(BuildContext context, HomeData data) {
    const gap = SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl));
    const headingGap = SliverToBoxAdapter(
      child: SizedBox(height: AppSpacing.md),
    );

    return [
      SliverToBoxAdapter(
        child: BannerCarousel(
          slides: data.banners
              .map(
                (b) => BannerSlide(
                  imageUrl: b.imageUrl,
                  title: b.title,
                  subtitle: b.subtitle,
                  ctaLabel: b.ctaLabel,
                  onTap: () => _openBanner(context, b),
                ),
              )
              .toList(),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
      SliverToBoxAdapter(child: ExploreBento(categories: data.categories)),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xs + 2)),
      const SliverToBoxAdapter(child: QuickActions()),
      // Tighter than the other sections: the category block belongs to the
      // quick-actions card right above it.
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
      SliverToBoxAdapter(
        child: SectionHeading(
          title: 'Shop by category',
          onAction: () => context.go(AppRoutes.categories),
        ),
      ),
      headingGap,
      SliverToBoxAdapter(child: _CategoryGrid(categories: data.categories)),
      gap,
      if (data.featuredVendors.isNotEmpty) ...[
        SliverToBoxAdapter(
          child: SectionHeading(
            title: 'Featured shops',
            subtitle: 'Verified sellers across India',
            onAction: () => context.push(AppRoutes.shops),
          ),
        ),
        headingGap,
        SliverToBoxAdapter(child: _VendorRow(vendors: data.featuredVendors)),
        gap,
      ],
      // One row of shops per category; products open inside a shop.
      for (final section in data.shopsByCategory) ...[
        SliverToBoxAdapter(
          child: SectionHeading(
            title: '${section.category.name} shops',
            subtitle:
                '${section.shops.length} ${section.shops.length == 1 ? 'shop' : 'shops'} near you',
            onAction: () => context.push(
              AppRoutes.shopList(categoryId: section.category.id),
            ),
          ),
        ),
        headingGap,
        SliverToBoxAdapter(child: _VendorRow(vendors: section.shops)),
        gap,
      ],
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
    ];
  }
}

/// 4 x 2 grid: first 7 categories + "More".
class _CategoryGrid extends StatelessWidget {
  final List<Category> categories;

  const _CategoryGrid({required this.categories});

  @override
  Widget build(BuildContext context) {
    final shown = categories.take(7).toList();
    final tiles = <Widget>[
      ...shown.map(
        (c) => CategoryTile(
          label: c.name,
          iconKey: c.iconKey,
          onTap: () => context.push(AppRoutes.shopList(categoryId: c.id)),
        ),
      ),
      CategoryTile(
        label: 'More',
        iconKey: 'more',
        onTap: () => context.go(AppRoutes.categories),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.92,
        children: tiles,
      ),
    );
  }
}

class _VendorRow extends StatelessWidget {
  final List<Vendor> vendors;

  const _VendorRow({required this.vendors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: VendorCard.height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        itemCount: vendors.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.gridGap),
        itemBuilder: (context, i) => VendorCard(vendor: vendors[i]),
      ),
    );
  }
}
