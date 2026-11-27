import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';

/// Icon + soft tint for a category's [iconKey]. Kept in the UI layer so
/// the domain model stays free of Flutter types.
class CategoryVisual {
  final IconData icon;
  final Color color;

  const CategoryVisual(this.icon, this.color);

  static CategoryVisual of(String iconKey) => switch (iconKey) {
    'electronics' => const CategoryVisual(
      Icons.devices_other_rounded,
      Color(0xFF2F6FDB),
    ),
    'fashion' => const CategoryVisual(
      Icons.checkroom_rounded,
      Color(0xFFC2185B),
    ),
    'home' => const CategoryVisual(Icons.chair_rounded, Color(0xFF8D5A2B)),
    'beauty' => const CategoryVisual(Icons.spa_rounded, Color(0xFFD1477A)),
    'grocery' => const CategoryVisual(
      Icons.local_grocery_store_rounded,
      Color(0xFF2E8B57),
    ),
    'automotive' => const CategoryVisual(
      Icons.directions_car_rounded,
      Color(0xFF455A64),
    ),
    'construction' => const CategoryVisual(
      Icons.construction_rounded,
      Color(0xFFD9822B),
    ),
    'sports' => const CategoryVisual(
      Icons.fitness_center_rounded,
      Color(0xFF00897B),
    ),
    'more' => const CategoryVisual(Icons.apps_rounded, AppColors.primary),
    _ => const CategoryVisual(Icons.category_rounded, AppColors.primary),
  };
}
