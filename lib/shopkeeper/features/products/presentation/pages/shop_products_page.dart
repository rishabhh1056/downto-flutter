import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/price_text.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/providers/shop_product_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/widgets/shop_product_widgets.dart';

enum _Filter { all, live, hidden }

/// The shop's catalogue: filter, show/hide, edit and delete products.
class ShopProductsPage extends ConsumerStatefulWidget {
  const ShopProductsPage({super.key});

  @override
  ConsumerState<ShopProductsPage> createState() => _ShopProductsPageState();
}

class _ShopProductsPageState extends ConsumerState<ShopProductsPage> {
  _Filter _filter = _Filter.all;

  Future<void> _delete(ShopProduct p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          '"${p.name}" will be removed from your shop. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(shopProductsProvider.notifier).delete(p.id);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Product deleted')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(shopProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Products')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.shopkeeperAddProduct),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add product'),
      ),
      body: AsyncValueView<List<ShopProduct>>(
        value: products,
        onRetry: () => ref.invalidate(shopProductsProvider),
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No products yet',
              message:
                  'Add products with price and details so customers can find and enquire about them.',
              actionLabel: 'Add product',
              onAction: () => context.push(AppRoutes.shopkeeperAddProduct),
            );
          }
          final live = all.where((p) => p.isActive).length;
          final list = switch (_filter) {
            _Filter.all => all,
            _Filter.live => all.where((p) => p.isActive).toList(),
            _Filter.hidden => all.where((p) => !p.isActive).toList(),
          };
          return Column(
            children: [
              Container(
                color: AppColors.surface,
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                    vertical: AppSpacing.sm + 2,
                  ),
                  children: [
                    _chip('All (${all.length})', _Filter.all),
                    _chip('Live ($live)', _Filter.live),
                    _chip('Hidden (${all.length - live})', _Filter.hidden),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(
                        icon: Icons.filter_alt_off_outlined,
                        title: 'Nothing here',
                        message: 'No products match this filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          AppSpacing.screen,
                          AppSpacing.screen,
                          96,
                        ),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.gridGap),
                        itemBuilder: (_, i) => _ProductRow(
                          product: list[i],
                          onToggle: (v) => ref
                              .read(shopProductsProvider.notifier)
                              .setActive(list[i].id, v),
                          onDelete: () => _delete(list[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, _Filter value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
        ),
        labelStyle: TextStyle(
          fontSize: 12.5,
          color: selected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
        onSelected: (_) => setState(() => _filter = value),
      ),
    );
  }
}

class _ProductRow extends ConsumerWidget {
  final ShopProduct product;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;

  const _ProductRow({
    required this.product,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Names come from the API categories (older products may hold the
    // subcategory id in `categoryId`).
    final all = ref.watch(catalogProvider).value ?? const <Category>[];
    final category = all
        .where(
          (c) =>
              c.id == product.categoryId ||
              c.subcategoryById(product.categoryId) != null,
        )
        .firstOrNull;
    final subcategory =
        category?.subcategoryById(product.subcategoryId) ??
        category?.subcategoryById(product.categoryId);
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.shopkeeperEditProduct(product.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              ShopProductThumb(product: product),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subcategory?.name ?? category?.name ?? '',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: PriceText(
                            price: product.price,
                            mrp: product.mrp,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ActiveChip(active: product.isActive),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Switch(
                    value: product.isActive,
                    onChanged: onToggle,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.success,
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'More',
                    icon: const Icon(Icons.more_horiz_rounded),
                    onSelected: (v) => v == 'edit'
                        ? context.push(
                            AppRoutes.shopkeeperEditProduct(product.id),
                          )
                        : onDelete(),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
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
