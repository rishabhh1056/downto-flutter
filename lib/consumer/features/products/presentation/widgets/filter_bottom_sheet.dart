import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';

/// Opens the filter sheet; resolves with the new filter, or null if dismissed.
Future<ProductFilter?> showProductFilterSheet(
  BuildContext context, {
  required ProductFilter initial,
  required List<Category> categories,
  required List<Vendor> vendors,
  bool lockCategory = false,
  bool lockVendor = false,
}) {
  return showModalBottomSheet<ProductFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _FilterSheet(
      initial: initial,
      categories: categories,
      vendors: vendors,
      lockCategory: lockCategory,
      lockVendor: lockVendor,
    ),
  );
}

/// Opens the sort sheet; resolves with the chosen sort, or null.
Future<ProductSort?> showProductSortSheet(
  BuildContext context,
  ProductSort current,
) {
  return showModalBottomSheet<ProductSort>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              AppSpacing.sm,
            ),
            child: Text('Sort by', style: AppTextStyles.titleMedium),
          ),
          RadioGroup<ProductSort>(
            groupValue: current,
            onChanged: (v) => Navigator.pop(context, v),
            child: Column(
              children: ProductSort.values
                  .map(
                    (s) => RadioListTile<ProductSort>(
                      value: s,
                      title: Text(s.label, style: AppTextStyles.bodyLarge),
                      activeColor: AppColors.primary,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  final ProductFilter initial;
  final List<Category> categories;
  final List<Vendor> vendors;
  final bool lockCategory;
  final bool lockVendor;

  const _FilterSheet({
    required this.initial,
    required this.categories,
    required this.vendors,
    required this.lockCategory,
    required this.lockVendor,
  });

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ProductFilter _f = widget.initial;

  Category? get _category {
    for (final c in widget.categories) {
      if (c.id == _f.categoryId) return c;
    }
    return null;
  }

  List<String> get _cities =>
      (widget.vendors.map((v) => v.city).toSet().toList()..sort());

  void _reset() {
    setState(() {
      _f = ProductFilter(
        query: _f.query,
        sort: _f.sort,
        categoryId: widget.lockCategory ? widget.initial.categoryId : null,
        vendorId: widget.lockVendor ? widget.initial.vendorId : null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              0,
              AppSpacing.sm,
              0,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Filters', style: AppTextStyles.titleMedium),
                ),
                TextButton(onPressed: _reset, child: const Text('Clear all')),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                if (!widget.lockCategory) ...[
                  _title('Category'),
                  _chips<String>(
                    options: widget.categories
                        .map((c) => (c.id, c.name))
                        .toList(),
                    selected: _f.categoryId,
                    onSelected: (id) => setState(() {
                      _f = _f.copyWith(
                        categoryId: () => id,
                        subcategoryId: () => null,
                      );
                    }),
                  ),
                ],
                if (category != null && category.subcategories.isNotEmpty) ...[
                  _title('Subcategory'),
                  _chips<String>(
                    options: category.subcategories
                        .map((s) => (s.id, s.name))
                        .toList(),
                    selected: _f.subcategoryId,
                    onSelected: (id) => setState(
                      () => _f = _f.copyWith(subcategoryId: () => id),
                    ),
                  ),
                ],
                _title('Price range'),
                _chips<PriceRange>(
                  options: PriceRange.values.map((p) => (p, p.label)).toList(),
                  selected: _f.priceRange,
                  onSelected: (p) =>
                      setState(() => _f = _f.copyWith(priceRange: () => p)),
                ),
                if (!widget.lockVendor) ...[
                  _title('Vendor'),
                  _chips<String>(
                    options: widget.vendors
                        .map((v) => (v.id, v.shopName))
                        .toList(),
                    selected: _f.vendorId,
                    onSelected: (id) =>
                        setState(() => _f = _f.copyWith(vendorId: () => id)),
                  ),
                ],
                _title('Location', trailing: 'City-level for now'),
                _chips<String>(
                  options: _cities.map((c) => (c, c)).toList(),
                  selected: _f.city,
                  onSelected: (c) =>
                      setState(() => _f = _f.copyWith(city: () => c)),
                ),
              ],
            ),
          ),
          const Divider(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: PrimaryButton(
                label: 'Apply filters',
                onPressed: () => Navigator.pop(context, _f),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(String text, {String? trailing}) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
    child: Row(
      children: [
        Text(text, style: AppTextStyles.titleSmall),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            trailing,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    ),
  );

  /// Single-select chips; tapping the selected chip clears it.
  Widget _chips<T>({
    required List<(T, String)> options,
    required T? selected,
    required ValueChanged<T?> onSelected,
  }) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: options.map((o) {
        final isSelected = o.$1 == selected;
        return ChoiceChip(
          label: Text(o.$2),
          selected: isSelected,
          showCheckmark: false,
          labelStyle: AppTextStyles.bodySmall.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
          onSelected: (_) => onSelected(isSelected ? null : o.$1),
        );
      }).toList(),
    );
  }
}
