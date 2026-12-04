import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_header.dart';
import 'package:nukkad_mart/core/widgets/section_heading.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/widgets/shop_status_banner.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/widgets/shop_inquiry_widgets.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/providers/shop_product_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/widgets/shop_product_widgets.dart';

/// Shopkeeper dashboard: review status, key numbers, shortcuts, latest
/// enquiries and products. All numbers are computed from the shop's data.
class ShopkeeperHomePage extends ConsumerWidget {
  const ShopkeeperHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(shopAccountProvider);
    if (account == null) {
      return const SizedBox.shrink(); // router redirects to onboarding
    }

    final products =
        ref.watch(shopProductsProvider).value ?? const <ShopProduct>[];
    final inquiries =
        ref.watch(shopInquiriesProvider).value ?? const <ShopInquiry>[];
    final newCount = inquiries
        .where((e) => e.status == ShopInquiryStatus.newInquiry)
        .length;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(shopProductsProvider);
          ref.invalidate(shopInquiriesProvider);
          await ref.read(shopInquiriesProvider.future);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            AppHeader(
              mode: AppMode.shopkeeper,
              title: account.shopName,
              subtitle: account.location,
              leadingIcon: Icons.storefront_outlined,
              hasNotificationBadge: newCount > 0,
              onNotificationsTap: () =>
                  context.go(AppRoutes.shopkeeperInquiries),
              onProfileTap: () => context.go(AppRoutes.shopkeeperShop),
            ),
            if (account.status != ShopStatus.approved) ...[
              Padding(
                padding: AppSpacing.screenPadding,
                child: ShopStatusBanner(status: account.status),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            Padding(
              padding: AppSpacing.screenPadding,
              child: _StatsGrid(products: products, inquiries: inquiries),
            ),
            const SizedBox(height: AppSpacing.lg),
            _QuickActions(account: account),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeading(
              title: 'Recent inquiries',
              subtitle: newCount > 0 ? '$newCount new' : null,
              onAction: () => context.go(AppRoutes.shopkeeperInquiries),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: AppSpacing.screenPadding,
              child: inquiries.isEmpty
                  ? const _EmptyHint(
                      icon: Icons.forum_outlined,
                      text:
                          'Customer enquiries for your products will appear here.',
                    )
                  : Column(
                      children: [
                        for (final e in inquiries.take(3)) ...[
                          ShopInquiryCard(inquiry: e),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeading(
              title: 'Your products',
              subtitle: '${products.length} listed',
              onAction: () => context.go(AppRoutes.shopkeeperProducts),
            ),
            const SizedBox(height: AppSpacing.md),
            if (products.isEmpty)
              Padding(
                padding: AppSpacing.screenPadding,
                child: _EmptyHint(
                  icon: Icons.inventory_2_outlined,
                  text:
                      'Add your first product so customers can discover your shop.',
                  action: PrimaryButton(
                    label: 'Add product',
                    icon: Icons.add_rounded,
                    expand: false,
                    onPressed: () =>
                        context.push(AppRoutes.shopkeeperAddProduct),
                  ),
                ),
              )
            else
              SizedBox(
                height: 228,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: AppSpacing.screenPadding,
                  itemCount: products.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.gridGap),
                  itemBuilder: (_, i) =>
                      ShopProductMiniCard(product: products[i]),
                ),
              ),
            const SizedBox(height: AppSpacing.xxxl),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final List<ShopProduct> products;
  final List<ShopInquiry> inquiries;

  const _StatsGrid({required this.products, required this.inquiries});

  int _count(ShopInquiryStatus s) =>
      inquiries.where((e) => e.status == s).length;

  @override
  Widget build(BuildContext context) {
    final live = products.where((p) => p.isActive).length;
    final stats = <(IconData, Color, String, String)>[
      (
        Icons.inventory_2_rounded,
        AppColors.primary,
        '$live',
        'Live products${products.length != live ? ' of ${products.length}' : ''}',
      ),
      (
        Icons.mark_email_unread_rounded,
        AppColors.info,
        '${_count(ShopInquiryStatus.newInquiry)}',
        'New inquiries',
      ),
      (
        Icons.forum_rounded,
        AppColors.secondary,
        '${inquiries.length}',
        'Total inquiries',
      ),
      (
        Icons.verified_rounded,
        AppColors.success,
        '${_count(ShopInquiryStatus.converted)}',
        'Converted',
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.gridGap,
      crossAxisSpacing: AppSpacing.gridGap,
      childAspectRatio: 1.9,
      children: [
        for (final s in stats)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: s.$2.withValues(alpha: 0.1),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(s.$1, color: s.$2, size: 21),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.$3,
                        style: AppTextStyles.headline.copyWith(fontSize: 20),
                      ),
                      Text(
                        s.$4,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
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

class _QuickActions extends StatelessWidget {
  final ShopAccount account;

  const _QuickActions({required this.account});

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.add_box_rounded,
        'Add product',
        AppColors.primary,
        () => context.push(AppRoutes.shopkeeperAddProduct),
      ),
      (
        Icons.forum_rounded,
        'Inquiries',
        AppColors.info,
        () => context.go(AppRoutes.shopkeeperInquiries),
      ),
      (
        Icons.smart_display_rounded,
        'Reels',
        AppColors.reels,
        () => context.push(AppRoutes.shopkeeperReels),
      ),
      (
        Icons.photo_library_rounded,
        'Banners',
        const Color(0xFFD9822B),
        () => context.push(AppRoutes.shopkeeperBanners),
      ),
      (
        Icons.edit_note_rounded,
        'Edit shop',
        const Color(0xFF6A3FB5),
        () => context.push(AppRoutes.shopkeeperEditShop),
      ),
      (
        Icons.share_rounded,
        'Share shop',
        AppColors.success,
        () {
          Clipboard.setData(
            ClipboardData(
              text: '${account.shopName} on Nukkad Mart · ${account.location}',
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Shop details copied. Your public shop link will be available after approval.',
              ),
            ),
          );
        },
      ),
    ];

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.xlAll,
          border: Border.all(color: AppColors.border),
        ),
        // 3 per row: six actions stay readable on small phones.
        child: LayoutBuilder(
          builder: (context, constraints) => Wrap(
            runSpacing: AppSpacing.md,
            children: [
              for (final a in actions)
                SizedBox(
                  width: constraints.maxWidth / 3,
                  child: InkWell(
                    onTap: a.$4,
                    borderRadius: AppRadius.mdAll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: a.$3.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(a.$1, color: a.$3, size: 23),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            a.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final IconData icon;
  final String text;
  final Widget? action;

  const _EmptyHint({required this.icon, required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.textMuted, size: 30),
          const SizedBox(height: AppSpacing.sm),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}
