import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_icon.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/price_text.dart';
import 'package:nukkad_mart/core/widgets/section_heading.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';
import 'package:nukkad_mart/consumer/features/cart/presentation/widgets/cart_icon_button.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/widgets/wishlist_button.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';

/// Inquiry-based product page: no cart / buy — the customer calls,
/// WhatsApps or sends an enquiry to the vendor.
class ProductDetailPage extends ConsumerWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productAsync = ref.watch(productByIdProvider(productId));

    return productAsync.when(
      loading: () => Scaffold(appBar: AppBar(), body: const DetailSkeleton()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(productByIdProvider(productId)),
        ),
      ),
      data: (product) {
        if (product == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'Product not available',
              message: 'This product may have been removed by the vendor.',
            ),
          );
        }
        final vendor = ref.watch(vendorByIdProvider(product.vendorId)).value;
        return _ProductDetailView(product: product, vendor: vendor);
      },
    );
  }
}

class _ProductDetailView extends ConsumerWidget {
  final Product product;
  final Vendor? vendor;

  const _ProductDetailView({required this.product, required this.vendor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoryName = ref
        .watch(categoryByIdProvider(product.categoryId))
        .value
        ?.name;
    final similar =
        ref.watch(similarProductsProvider(product.id)).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          WishlistButton(productId: product.id, overlay: false, size: 24),
          const CartIconButton(),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _ImageCarousel(images: product.imageUrls),
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.lg,
              AppSpacing.screen,
              AppSpacing.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (categoryName != null)
                  Text(
                    categoryName.toUpperCase(),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      letterSpacing: 0.6,
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(product.name, style: AppTextStyles.titleLarge),
                const SizedBox(height: AppSpacing.md),
                PriceText(
                  price: product.price,
                  mrp: product.mrp,
                  size: PriceTextSize.large,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Final price & availability are confirmed by the vendor.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (vendor != null) _VendorSection(vendor: vendor!),
          const SizedBox(height: AppSpacing.sm),
          _Section(
            title: 'Description',
            child: Text(
              product.description,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (product.specifications.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _Section(
              title: 'Specifications',
              child: _SpecsTable(specs: product.specifications),
            ),
          ],
          if (similar.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            const SectionHeading(title: 'Similar products'),
            const SizedBox(height: AppSpacing.md),
            HorizontalProductList(products: similar),
          ],
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
      bottomNavigationBar: _ActionBar(product: product, vendor: vendor),
    );
  }
}

class _ImageCarousel extends StatefulWidget {
  final List<String> images;

  const _ImageCarousel({required this.images});

  @override
  State<_ImageCarousel> createState() => _ImageCarouselState();
}

class _ImageCarouselState extends State<_ImageCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images.isEmpty ? [''] : widget.images;
    return AspectRatio(
      aspectRatio: 1.1,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) => AppNetworkImage(url: images[i]),
          ),
          if (images.length > 1)
            Positioned(
              bottom: AppSpacing.md,
              right: AppSpacing.md,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.scrim,
                  borderRadius: AppRadius.pillAll,
                ),
                child: Text(
                  '${_index + 1}/${images.length}',
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _SpecsTable extends StatelessWidget {
  final List<ProductSpec> specs;

  const _SpecsTable({required this.specs});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        children: [
          for (var i = 0; i < specs.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: i.isEven
                    ? AppColors.surfaceMuted.withValues(alpha: 0.6)
                    : null,
                border: i == 0
                    ? null
                    : const Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(specs[i].label, style: AppTextStyles.bodySmall),
                  ),
                  Expanded(
                    child: Text(
                      specs[i].value,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _VendorSection extends StatelessWidget {
  final Vendor vendor;

  const _VendorSection({required this.vendor});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => context.push(AppRoutes.vendor(vendor.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Row(
            children: [
              InitialsAvatar(
                name: vendor.shopName,
                imageUrl: vendor.logoUrl,
                size: 48,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sold by',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            vendor.shopName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.titleSmall,
                          ),
                        ),
                        if (vendor.isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: AppColors.info,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            '${vendor.location}, ${vendor.state}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                'Visit shop',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionBar extends ConsumerWidget {
  final Product product;
  final Vendor? vendor;

  const _ActionBar({required this.product, required this.vendor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = vendor;
    final inWishlist = ref.watch(
      wishlistProvider.select(
        (s) => s.value?.productIds.contains(product.id) ?? false,
      ),
    );

    Future<void> handleInquiryBagAction() async {
      if (inWishlist) {
        context.go(AppRoutes.wishlist);
        return;
      }
      try {
        await ref.read(wishlistProvider.notifier).toggle(product.id);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: const Text('Added to Inquiry Bag'),
              action: SnackBarAction(
                label: 'VIEW BAG',
                onPressed: () => context.push(AppRoutes.wishlist),
              ),
            ),
          );
      } on DifferentShopWishlistException catch (ex) {
        if (!context.mounted) return;
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Change Shop in Inquiry Bag?'),
            content: Text(
              'Aapki wishlist me already "${ex.currentShopName}" ke products hain. '
              'Kya aap purani wishlist clear karke "${ex.newShopName}" ka product add karna chahte hain?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Clear & Add'),
              ),
            ],
          ),
        );
        if (confirm == true && context.mounted) {
          await ref
              .read(wishlistProvider.notifier)
              .toggle(product.id, clearPrevious: true);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: const Text('Inquiry Bag updated with new shop item'),
                action: SnackBarAction(
                  label: 'VIEW BAG',
                  onPressed: () => context.push(AppRoutes.wishlist),
                ),
              ),
            );
        }
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update Inquiry Bag: $e')),
        );
      }
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SecondaryButton(
                label: inWishlist ? 'View Inquiry Bag' : 'Add to Inquiry Bag',
                icon: inWishlist
                    ? Icons.shopping_bag_rounded
                    : Icons.add_shopping_cart_rounded,
                onPressed: handleInquiryBagAction,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  _SquareAction(
                    icon: Icons.call_outlined,
                    tooltip: 'Call vendor',
                    color: AppColors.primary,
                    onTap: v == null
                        ? null
                        : () => ContactLauncher.call(context, v.phone),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _SquareAction(
                    icon: FontAwesomeIcons.whatsapp,
                    tooltip: 'WhatsApp vendor',
                    color: AppColors.whatsapp,
                    onTap: v == null
                        ? null
                        : () => ContactLauncher.whatsApp(
                            context,
                            v.whatsapp,
                            message:
                                'Hi ${v.shopName}, I\'m interested in "${product.name}" listed on Nukkad Mart.',
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Enquiry Now',
                      icon: Icons.send_rounded,
                      onPressed: () =>
                          context.push(AppRoutes.enquire(product.id)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareAction extends StatelessWidget {
  final Object icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onTap;

  const _SquareAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: color.withValues(alpha: 0.35)),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
          ),
          child: SizedBox(
            width: 48,
            height: 48,
            child: AppIcon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}
