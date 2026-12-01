import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/nearby_shop_card.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';

/// Two-pane category browser (shop-first flow): categories on the left; on
/// the right the selected category's nearby shops with subcategory filter
/// chips. Tapping a shop opens it (on the chosen subcategory).
class CategoriesPage extends ConsumerStatefulWidget {
  const CategoriesPage({super.key});

  @override
  ConsumerState<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends ConsumerState<CategoriesPage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: AsyncValueView<List<Category>>(
        value: categories,
        onRetry: () => ref.invalidate(categoriesProvider),
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.grid_view_rounded,
              title: 'No categories yet',
              message: 'Categories will appear here soon.',
            );
          }
          final selected = list.firstWhere(
            (c) => c.id == _selectedId,
            orElse: () => list.first,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryRail(
                categories: list,
                selectedId: selected.id,
                onSelect: (c) => setState(() => _selectedId = c.id),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _CategoryShopsPanel(
                  key: ValueKey(selected.id),
                  category: selected,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryRail extends StatelessWidget {
  final List<Category> categories;
  final String selectedId;
  final ValueChanged<Category> onSelect;

  const _CategoryRail({
    required this.categories,
    required this.selectedId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      color: AppColors.surface,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        itemCount: categories.length,
        itemBuilder: (context, i) {
          final c = categories[i];
          final active = c.id == selectedId;
          final visual = CategoryVisual.of(c.iconKey);
          return InkWell(
            onTap: () => onSelect(c),
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.md,
                horizontal: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: active ? AppColors.primarySoft : null,
                border: Border(
                  left: BorderSide(
                    color: active ? AppColors.primary : Colors.transparent,
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.surface
                          : visual.color.withValues(alpha: 0.09),
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Icon(visual.icon, color: visual.color, size: 22),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontSize: 11.5,
                      color: active ? AppColors.primary : AppColors.textPrimary,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Right pane: the category's nearby shops, filterable by subcategory.
class _CategoryShopsPanel extends ConsumerStatefulWidget {
  final Category category;

  const _CategoryShopsPanel({super.key, required this.category});

  @override
  ConsumerState<_CategoryShopsPanel> createState() =>
      _CategoryShopsPanelState();
}

class _CategoryShopsPanelState extends ConsumerState<_CategoryShopsPanel> {
  /// Selected subcategory; null = all.
  String? _subId;

  Category get category => widget.category;

  @override
  Widget build(BuildContext context) {
    final query = (categoryId: category.id, subcategoryId: null);
    final shopsAsync = ref.watch(shopsByCategoryProvider(query));

    return AsyncValueView<List<Vendor>>(
      value: shopsAsync,
      loading: const ShopCardsSkeleton(),
      onRetry: () => ref.invalidate(shopsByCategoryProvider(query)),
      data: (all) {
        int countFor(String subId) =>
            all.where((v) => v.subcategoryIds.contains(subId)).length;
        // Only subcategories that actually have shops (no dead-end filters).
        final subs = category.subcategories
            .where((s) => countFor(s.id) > 0)
            .toList();
        final subId = subs.any((s) => s.id == _subId) ? _subId : null;
        final shops = subId == null
            ? all
            : all.where((v) => v.subcategoryIds.contains(subId)).toList();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _PanelHeader(category: category, shopCount: all.length),
            ),
            if (subs.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      AppSpacing.xs,
                    ),
                    children: [
                      _chip('All', null, subId),
                      for (final s in subs)
                        _chip('${s.name} (${countFor(s.id)})', s.id, subId),
                    ],
                  ),
                ),
              ),
            if (shops.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'No shops yet',
                  message:
                      'Shops in this category will appear here as vendors join Nukkad Mart.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xxxl,
                ),
                sliver: SliverList.separated(
                  itemCount: shops.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) =>
                      NearbyShopCard(vendor: shops[i], subcategoryId: subId),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, String? value, String? selected) {
    final isSelected = selected == value;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
        onSelected: (_) => setState(() => _subId = value),
      ),
    );
  }
}

/// Category name, shop count and "View all" (full-screen shop list).
class _PanelHeader extends StatelessWidget {
  final Category category;
  final int shopCount;

  const _PanelHeader({required this.category, required this.shopCount});

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category.iconKey);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Material(
        color: visual.color.withValues(alpha: 0.07),
        borderRadius: AppRadius.lgAll,
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () =>
              context.push(AppRoutes.shopList(categoryId: category.id)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(visual.icon, color: visual.color, size: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: AppTextStyles.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$shopCount ${shopCount == 1 ? 'shop' : 'shops'} near ${AppConstants.defaultLocation}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  'View all',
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
      ),
    );
  }
}
