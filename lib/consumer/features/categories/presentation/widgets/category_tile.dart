import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// Compact tile (icon above label) used in the home category grid.
class CategoryTile extends StatelessWidget {
  final String label;
  final String iconKey;
  final VoidCallback onTap;

  const CategoryTile({
    super.key,
    required this.label,
    required this.iconKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(iconKey);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: visual.color.withValues(alpha: 0.09),
                borderRadius: AppRadius.lgAll,
              ),
              child: Icon(visual.icon, color: visual.color, size: 26),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
