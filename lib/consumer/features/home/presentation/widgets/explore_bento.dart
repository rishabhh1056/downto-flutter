import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';

/// Home "explore" block: one tall featured category on the left and up to
/// four compact category cards stacked on the right.
class ExploreBento extends StatelessWidget {
  final List<Category> categories;

  /// Which categories appear (first = large card). Missing ids are skipped.
  final List<String> categoryIds;

  const ExploreBento({
    super.key,
    required this.categories,
    this.categoryIds = const [
      'fashion',
      'electronics',
      'grocery',
      'home_furniture',
      'construction',
    ],
  });

  static const double _smallHeight = 84;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final c in categories) c.id: c};
    final picked = categoryIds
        .map((id) => byId[id])
        .whereType<Category>()
        .toList();
    if (picked.isEmpty) return const SizedBox.shrink();

    final featured = picked.first;
    final rest = picked.skip(1).take(4).toList();
    final height = rest.isEmpty
        ? 220.0
        : rest.length * _smallHeight + (rest.length - 1) * AppSpacing.sm;

    return Padding(
      padding: AppSpacing.screenPadding,
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _FeaturedCard(category: featured)),
            if (rest.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  children: [
                    for (var i = 0; i < rest.length; i++) ...[
                      if (i > 0) const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        height: _smallHeight,
                        child: _CompactCard(category: rest[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Deep shade of the category tint, used as the card background.
Color _deep(String iconKey, [double amount = 0.38]) =>
    Color.lerp(CategoryVisual.of(iconKey).color, Colors.black, amount)!;

void _open(BuildContext context, Category c) =>
    context.push(AppRoutes.shopList(categoryId: c.id));

class _FeaturedCard extends StatelessWidget {
  final Category category;

  const _FeaturedCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category.iconKey);
    return Material(
      color: _deep(category.iconKey, 0.5),
      borderRadius: AppRadius.xlAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, category),
        child: Stack(
          children: [
            // Image bleeding off the bottom-right corner
            Positioned(
              right: -28,
              bottom: -20,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                    width: 6,
                  ),
                ),
                child: ClipOval(
                  child: AppNetworkImage(
                    url: category.imageUrl,
                    fallbackIcon: visual.icon,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(visual.icon, color: Colors.white, size: 24),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    category.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.headline.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${category.shopCount} local ${category.shopCount == 1 ? 'shop' : 'shops'} near you',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.headerWarm,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Explore',
                          style: AppTextStyles.label.copyWith(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  final Category category;

  const _CompactCard({required this.category});

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category.iconKey);
    return Material(
      color: _deep(category.iconKey),
      borderRadius: AppRadius.lgAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, category),
        child: Stack(
          children: [
            // Small image peeking in from the right edge.
            Positioned(
              right: -18,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                      width: 3,
                    ),
                  ),
                  child: ClipOval(
                    child: AppNetworkImage(
                      url: category.imageUrl,
                      fallbackIcon: visual.icon,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                50,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Full name always visible: scale down instead of truncating.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      category.name,
                      maxLines: 1,
                      style: AppTextStyles.titleSmall.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.subcategories
                        .take(2)
                        .map((s) => s.name)
                        .join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Explore',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
