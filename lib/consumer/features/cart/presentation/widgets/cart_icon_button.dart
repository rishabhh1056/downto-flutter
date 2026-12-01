import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';

/// App-bar icon that opens the Inquiry Bag (Wishlist), with the item count badge.
class CartIconButton extends ConsumerWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(wishlistCountProvider);
    return IconButton(
      tooltip: 'My Inquiry Bag',
      onPressed: () => context.go(AppRoutes.wishlist),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: AppColors.error,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
