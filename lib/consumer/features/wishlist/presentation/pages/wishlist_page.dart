import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(wishlistProductsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: AsyncValueView<List<Product>>(
        value: products,
        onRetry: () => ref.invalidate(wishlistProductsProvider),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'Your wishlist is empty',
              message:
                  'Tap the heart on any product to save it here and enquire later.',
              actionLabel: 'Explore products',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              ProductSliverGrid(products: list),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
            ],
          );
        },
      ),
    );
  }
}
