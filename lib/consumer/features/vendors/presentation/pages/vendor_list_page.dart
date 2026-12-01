import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/nearby_shop_card.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';

/// Shop listing.
/// - Without [categoryId]: "All shops", filterable by category.
/// - With [categoryId]: nearby shops of that category (nearest first),
///   filterable by subcategory.
///   Opening a shop with a subcategory selected jumps to that product section.
class VendorListPage extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? subcategoryId;

  const VendorListPage({super.key, this.categoryId, this.subcategoryId});

  @override
  ConsumerState<VendorListPage> createState() => _VendorListPageState();
}

class _VendorListPageState extends ConsumerState<VendorListPage> {
  /// Selected chip: a category id (all-shops mode) or a subcategory id.
  late String? _selected = widget.categoryId == null
      ? null
      : widget.subcategoryId;

  @override
  Widget build(BuildContext context) {
    final categoryId = widget.categoryId;
    if (categoryId == null) return _buildAllShops();

    final category = ref.watch(categoryByIdProvider(categoryId));
    final shops = ref.watch(
      shopsByCategoryProvider((categoryId: categoryId, subcategoryId: null)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          category.value?.name == null
              ? 'Shops'
              : '${category.value!.name} shops',
        ),
      ),
      body: AsyncValueView<List<Vendor>>(
        value: shops,
        loading: const ShopCardsSkeleton(),
        onRetry: () => ref.invalidate(
          shopsByCategoryProvider((
            categoryId: categoryId,
            subcategoryId: null,
          )),
        ),
        data: (all) {
          final subs = category.value?.subcategories ?? const <Subcategory>[];
          final list = _selected == null
              ? all
              : all.where((v) => v.subcategoryIds.contains(_selected)).toList();
          return _ListWithChips(
            chips: [
              _chip('All (${all.length})', null),
              for (final s in subs.where(
                (s) => all.any((v) => v.subcategoryIds.contains(s.id)),
              ))
                _chip(s.name, s.id),
            ],
            shops: list,
            subcategoryId: _selected,
            caption: 'Nearby shops around ${AppConstants.defaultLocation}',
            emptyTitle: all.isEmpty
                ? 'No shops yet'
                : 'No shops for this subcategory',
          );
        },
      ),
    );
  }

  Widget _buildAllShops() {
    final vendors = ref.watch(vendorsProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];

    return Scaffold(
      appBar: AppBar(title: const Text('All shops')),
      body: AsyncValueView<List<Vendor>>(
        value: vendors,
        loading: const ShopCardsSkeleton(),
        onRetry: () => ref.invalidate(vendorsProvider),
        data: (all) {
          final withShops = categories.where(
            (c) => all.any((v) => v.categoryId == c.id),
          );
          final list = _selected == null
              ? all
              : all.where((v) => v.categoryId == _selected).toList();
          return _ListWithChips(
            chips: [
              _chip('All (${all.length})', null),
              for (final c in withShops) _chip(c.name, c.id),
            ],
            shops: list,
            emptyTitle: 'No shops yet',
          );
        },
      ),
    );
  }

  Widget _chip(String label, String? value) {
    final selected = _selected == value;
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
        onSelected: (_) => setState(() => _selected = value),
      ),
    );
  }
}

class _ListWithChips extends StatelessWidget {
  final List<Widget> chips;
  final List<Vendor> shops;
  final String? subcategoryId;
  final String emptyTitle;

  /// Optional line above the list (e.g. "Nearby shops around Jaipur").
  final String? caption;

  const _ListWithChips({
    required this.chips,
    required this.shops,
    required this.emptyTitle,
    this.subcategoryId,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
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
            children: chips,
          ),
        ),
        const Divider(),
        Expanded(
          child: shops.isEmpty
              ? EmptyState(
                  icon: Icons.storefront_outlined,
                  title: emptyTitle,
                  message:
                      'Shops will appear here as vendors join Nukkad Mart.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  itemCount: shops.length + (caption == null ? 0 : 1),
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.gridGap),
                  itemBuilder: (_, i) {
                    if (caption != null && i == 0) {
                      return Row(
                        children: [
                          const Icon(
                            Icons.near_me_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '$caption · ${shops.length} ${shops.length == 1 ? 'shop' : 'shops'}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    final shop = shops[caption == null ? i : i - 1];
                    return NearbyShopCard(
                      vendor: shop,
                      subcategoryId: subcategoryId,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
