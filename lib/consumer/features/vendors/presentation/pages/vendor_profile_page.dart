import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/providers/reel_providers.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/image_viewer.dart';
import 'package:nukkad_mart/core/widgets/section_heading.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/vendor_contact_actions.dart';

class VendorProfilePage extends ConsumerWidget {
  final String vendorId;

  /// Product section to open first (e.g. when coming from a subcategory).
  final String? initialSubcategoryId;

  const VendorProfilePage({
    super.key,
    required this.vendorId,
    this.initialSubcategoryId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorAsync = ref.watch(vendorByIdProvider(vendorId));

    return vendorAsync.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingState()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(vendorByIdProvider(vendorId)),
        ),
      ),
      data: (vendor) => vendor == null
          ? Scaffold(
              appBar: AppBar(),
              body: const EmptyState(
                icon: Icons.storefront_outlined,
                title: 'Shop not found',
                message: 'This shop is no longer listed on Nukkad Mart.',
              ),
            )
          : _VendorView(
              vendor: vendor,
              initialSubcategoryId: initialSubcategoryId,
            ),
    );
  }
}

/// Shop page: header + the shop's products grouped by subcategory.
class _VendorView extends ConsumerStatefulWidget {
  final Vendor vendor;
  final String? initialSubcategoryId;

  const _VendorView({required this.vendor, this.initialSubcategoryId});

  @override
  ConsumerState<_VendorView> createState() => _VendorViewState();
}

class _VendorViewState extends ConsumerState<_VendorView> {
  /// null = all subcategories, each shown as its own section.
  late String? _selected = widget.initialSubcategoryId;

  Vendor get vendor => widget.vendor;

  @override
  Widget build(BuildContext context) {
    final filter = ProductFilter(vendorId: vendor.id);
    final products = ref.watch(productsProvider(filter));
    final subNames = {
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        for (final s in c.subcategories) s.id: s.name,
    };

    // Shop colour chosen by the shopkeeper: soft page + header tint, accent chips.
    final theme = ShopTheme.fromHex(vendor.colorHex);
    return Scaffold(
      backgroundColor: theme?.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: theme?.header ?? AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            leading: Navigator.canPop(context)
                ? Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.92),
                        foregroundColor: AppColors.textPrimary,
                      ),
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  )
                : null,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Center(child: _ShopReelsButton(vendorId: vendor.id)),
              ),
            ],
            // Title appears only once the banner has collapsed, so it never
            // sits on top of the image.
            flexibleSpace: LayoutBuilder(
              builder: (context, constraints) {
                final collapsed =
                    constraints.maxHeight <=
                    kToolbarHeight + MediaQuery.paddingOf(context).top + 4;
                return FlexibleSpaceBar(
                  collapseMode: CollapseMode.parallax,
                  titlePadding: const EdgeInsetsDirectional.only(
                    start: 64,
                    bottom: 16,
                    end: 16,
                  ),
                  title: collapsed
                      ? Text(
                          vendor.shopName,
                          style: AppTextStyles.titleMedium,
                          maxLines: 1,
                        )
                      : null,
                  // Swipe through the shop's banners; tap one for full screen.
                  background: _ShopBanners(vendor: vendor),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: _VendorHeader(vendor: vendor, theme: theme),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
          ...products.when(
            skipLoadingOnReload: true,
            loading: () => const [
              SliverToBoxAdapter(child: GridSkeleton(scrollable: false)),
            ],
            error: (_, _) => [
              SliverToBoxAdapter(
                child: ErrorState(
                  onRetry: () => ref.invalidate(productsProvider(filter)),
                ),
              ),
            ],
            data: (list) => list.isEmpty
                ? const [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.xxl),
                        child: EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'No products yet',
                          message: 'This shop has not listed any products yet.',
                        ),
                      ),
                    ),
                  ]
                : _productSlivers(list, subNames, theme),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
        ],
      ),
    );
  }

  List<Widget> _productSlivers(
    List<Product> products,
    Map<String, String> subNames,
    ShopTheme? theme,
  ) {
    // Group by subcategory, in the order the shop lists its subcategories;
    // anything else goes after.
    final order = [
      ...vendor.subcategoryIds,
      ...products
          .map((p) => p.subcategoryId)
          .where((id) => !vendor.subcategoryIds.contains(id)),
    ];
    final groups = <String, List<Product>>{};
    for (final id in order) {
      if (groups.containsKey(id)) continue;
      final items = products.where((p) => p.subcategoryId == id).toList();
      if (items.isNotEmpty) groups[id] = items;
    }

    String name(String id) => subNames[id] ?? 'Other';
    final selected = groups.containsKey(_selected) ? _selected : null;
    const sectionGap = SliverToBoxAdapter(
      child: SizedBox(height: AppSpacing.md),
    );

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.lg,
            AppSpacing.screen,
            AppSpacing.sm,
          ),
          child: Text(
            'Products (${products.length})',
            style: AppTextStyles.titleMedium,
          ),
        ),
      ),
      if (groups.length > 1)
        SliverToBoxAdapter(
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
                vertical: AppSpacing.xs,
              ),
              children: [
                _chip('All', null, selected, theme),
                for (final e in groups.entries)
                  _chip(
                    '${name(e.key)} (${e.value.length})',
                    e.key,
                    selected,
                    theme,
                  ),
              ],
            ),
          ),
        ),
      sectionGap,
      if (selected != null)
        ProductSliverGrid(products: groups[selected]!)
      else
        for (final e in groups.entries) ...[
          SliverToBoxAdapter(
            child: SectionHeading(
              title: name(e.key),
              subtitle:
                  '${e.value.length} ${e.value.length == 1 ? 'product' : 'products'}',
            ),
          ),
          sectionGap,
          ProductSliverGrid(products: e.value),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
    ];
  }

  Widget _chip(
    String label,
    String? value,
    String? selected,
    ShopTheme? theme,
  ) {
    final isSelected = selected == value;
    final accent = theme?.accent ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        side: BorderSide(
          color: isSelected ? accent : (theme?.border ?? AppColors.border),
        ),
        backgroundColor: theme == null ? null : Colors.white,
        selectedColor: theme == null ? null : accent.withValues(alpha: 0.16),
        labelStyle: TextStyle(
          fontSize: 12.5,
          color: isSelected ? accent : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
        onSelected: (_) => setState(() => _selected = value),
      ),
    );
  }
}

/// Red "Reels" pill on the shop banner: opens only this shop's reels.
/// Shows the reel count once loaded; hidden when the shop has none.
class _ShopReelsButton extends ConsumerWidget {
  final String vendorId;

  const _ShopReelsButton({required this.vendorId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(vendorReelsProvider(vendorId)).value?.length;
    if (count == 0) return const SizedBox.shrink();

    return Tooltip(
      message: 'Watch reels from this shop',
      child: Material(
        color: AppColors.reels,
        borderRadius: AppRadius.pillAll,
        child: InkWell(
          onTap: () => context.push(AppRoutes.shopReels(vendorId)),
          borderRadius: AppRadius.pillAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.textOnPrimary,
                  size: 20,
                ),
                const SizedBox(width: 3),
                Text(
                  count == null ? 'Reels' : 'Reels ($count)',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textOnPrimary,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VendorHeader extends StatelessWidget {
  final Vendor vendor;
  final ShopTheme? theme;

  const _VendorHeader({required this.vendor, this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: theme?.header ?? AppColors.surface,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.lg,
        AppSpacing.screen,
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tap the logo to see it full screen (only when the shop has one).
              GestureDetector(
                onTap: (vendor.logoUrl ?? '').isEmpty
                    ? null
                    : () => showImageViewer(
                        context,
                        vendor.logoUrl,
                        title: vendor.shopName,
                      ),
                child: InitialsAvatar(
                  name: vendor.shopName,
                  imageUrl: vendor.logoUrl,
                  tint: theme?.accent,
                  size: 56,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vendor.shopName,
                            style: AppTextStyles.titleLarge,
                          ),
                        ),
                        if (vendor.isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.verified_rounded,
                            size: 18,
                            color: AppColors.info,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusChip(
                          label: vendor.categoryName,
                          color: theme?.accent ?? AppColors.primary,
                        ),
                        StatusChip(
                          label: vendor.rating.toStringAsFixed(1),
                          icon: Icons.star_rounded,
                          color: AppColors.warning,
                        ),
                        if (vendor.yearsInBusiness > 0)
                          StatusChip(
                            label: '${vendor.yearsInBusiness} yrs in business',
                            color: AppColors.success,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            vendor.description,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _InfoRow(
            icon: Icons.location_on_outlined,
            text: '${vendor.location}, ${vendor.state}',
          ),
          if (vendor.openHours.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              icon: Icons.schedule_rounded,
              text: 'Open ${vendor.openHours}',
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          VendorContactActions(vendor: vendor),
          const SizedBox(height: AppSpacing.md),
          // Navigation to the shop (exact point when the shop pinned it).
          SecondaryButton(
            label: 'Get directions',
            icon: Icons.directions_rounded,
            color: AppColors.info,
            onPressed: () => ContactLauncher.directions(
              context,
              vendor.mapQuery,
              latitude: vendor.latitude,
              longitude: vendor.longitude,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: AppTextStyles.bodyMedium)),
      ],
    );
  }
}

/// The shop's banners at the top of the shop page: swipe between them (dots
/// show where you are), tap one to open the full-screen gallery at that image.
class _ShopBanners extends StatefulWidget {
  final Vendor vendor;

  const _ShopBanners({required this.vendor});

  @override
  State<_ShopBanners> createState() => _ShopBannersState();
}

class _ShopBannersState extends State<_ShopBanners> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final banners = widget.vendor.banners;
    if (banners.length <= 1) {
      final url = banners.isEmpty ? '' : banners.first;
      return GestureDetector(
        onTap: () =>
            showImageViewer(context, url, title: widget.vendor.shopName),
        child: AppNetworkImage(
          url: url,
          fallbackIcon: Icons.storefront_outlined,
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          itemCount: banners.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => GestureDetector(
            onTap: () => showImageGallery(
              context,
              banners,
              initialIndex: i,
              title: widget.vendor.shopName,
            ),
            child: AppNetworkImage(
              url: banners[i],
              fallbackIcon: Icons.storefront_outlined,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 10,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index ? Colors.white : Colors.white70,
                    borderRadius: AppRadius.pillAll,
                    boxShadow: const [
                      BoxShadow(color: Color(0x44000000), blurRadius: 3),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
