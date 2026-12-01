import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/app_search_bar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/filter_bottom_sheet.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/filter_sort_bar.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';

/// Product grid with in-list search, subcategory chips, filters and sorting.
class ProductListingPage extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? subcategoryId;
  final String? vendorId;
  final String? title;

  const ProductListingPage({
    super.key,
    this.categoryId,
    this.subcategoryId,
    this.vendorId,
    this.title,
  });

  @override
  ConsumerState<ProductListingPage> createState() => _ProductListingPageState();
}

class _ProductListingPageState extends ConsumerState<ProductListingPage> {
  late ProductFilter _filter = ProductFilter(
    categoryId: widget.categoryId,
    subcategoryId: widget.subcategoryId,
    vendorId: widget.vendorId,
  );
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _filter = _filter.copyWith(query: value));
    });
  }

  Future<void> _openFilters() async {
    final categories = await ref.read(categoriesProvider.future);
    final vendors = await ref.read(vendorsProvider.future);
    if (!mounted) return;
    final result = await showProductFilterSheet(
      context,
      initial: _filter,
      categories: categories,
      vendors: vendors,
      lockVendor: widget.vendorId != null,
    );
    if (result != null) setState(() => _filter = result);
  }

  Future<void> _openSort() async {
    final sort = await showProductSortSheet(context, _filter.sort);
    if (sort != null) setState(() => _filter = _filter.copyWith(sort: sort));
  }

  String _title(Category? category, String? vendorName) {
    if (category != null) {
      return category.subcategoryById(_filter.subcategoryId)?.name ??
          category.name;
    }
    if (vendorName != null) return vendorName;
    return widget.title ?? 'Products';
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider(_filter));
    final category = _filter.categoryId == null
        ? null
        : ref.watch(categoryByIdProvider(_filter.categoryId!)).value;
    final vendorName = widget.vendorId == null
        ? null
        : ref.watch(vendorByIdProvider(widget.vendorId!)).value?.shopName;

    return Scaffold(
      appBar: AppBar(title: Text(_title(category, vendorName))),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.md,
                    AppSpacing.screen,
                    0,
                  ),
                  child: AppSearchBar(
                    controller: _searchController,
                    hint: 'Search in this list',
                    onChanged: _onQueryChanged,
                    onClear: () => _onQueryChanged(''),
                  ),
                ),
                if (category != null && category.subcategories.isNotEmpty)
                  _SubcategoryChips(
                    category: category,
                    selectedId: _filter.subcategoryId,
                    onSelected: (id) => setState(
                      () => _filter = _filter.copyWith(subcategoryId: () => id),
                    ),
                  )
                else
                  const SizedBox(height: AppSpacing.sm),
                FilterSortBar(
                  resultCount: products.value?.length,
                  activeFilters: _filter.activeFilterCount,
                  sort: _filter.sort,
                  onFilter: _openFilters,
                  onSort: _openSort,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: AsyncValueView(
              value: products,
              loading: const GridSkeleton(),
              onRetry: () => ref.invalidate(productsProvider(_filter)),
              data: (list) {
                if (list.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    message: 'Try a different search or remove some filters.',
                    actionLabel: 'Clear filters',
                    onAction: () {
                      _searchController.clear();
                      setState(
                        () => _filter = ProductFilter(
                          categoryId: widget.categoryId,
                          vendorId: widget.vendorId,
                        ),
                      );
                    },
                  );
                }
                return CustomScrollView(
                  slivers: [
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.md),
                    ),
                    ProductSliverGrid(products: list),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xxl),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SubcategoryChips extends StatelessWidget {
  final Category category;
  final String? selectedId;
  final ValueChanged<String?> onSelected;

  const _SubcategoryChips({
    required this.category,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final items = <(String?, String)>[
      (null, 'All'),
      ...category.subcategories.map((s) => (s.id, s.name)),
    ];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          0,
        ),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final (id, label) = items[i];
          final selected = id == selectedId;
          return ChoiceChip(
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
            onSelected: (_) => onSelected(id),
          );
        },
      ),
    );
  }
}
