import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';

/// "N results · Filter · Sort" toolbar shared by listing and search screens.
class FilterSortBar extends StatelessWidget {
  final int? resultCount;
  final int activeFilters;
  final ProductSort sort;
  final VoidCallback onFilter;
  final VoidCallback onSort;

  const FilterSortBar({
    super.key,
    required this.resultCount,
    required this.activeFilters,
    required this.sort,
    required this.onFilter,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              resultCount == null
                  ? ''
                  : '$resultCount ${resultCount == 1 ? 'product' : 'products'}',
              style: AppTextStyles.bodySmall,
            ),
          ),
          _ToolButton(
            icon: Icons.tune_rounded,
            label: activeFilters > 0 ? 'Filter ($activeFilters)' : 'Filter',
            highlighted: activeFilters > 0,
            onTap: onFilter,
          ),
          const SizedBox(width: AppSpacing.sm),
          _ToolButton(
            icon: Icons.swap_vert_rounded,
            label: sort == ProductSort.relevance ? 'Sort' : sort.label,
            highlighted: sort != ProductSort.relevance,
            onTap: onSort,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? AppColors.primary : AppColors.textPrimary;
    return Material(
      color: highlighted ? AppColors.primarySoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.pillAll,
        side: BorderSide(
          color: highlighted
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 5),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 130),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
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
