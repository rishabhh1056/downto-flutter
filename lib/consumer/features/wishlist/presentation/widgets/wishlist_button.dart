import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';

/// Heart toggle bound to the wishlist. [overlay] renders it as a small white
/// disc for use on top of product images.
class WishlistButton extends ConsumerWidget {
  final String productId;
  final bool overlay;
  final double size;

  const WishlistButton({
    super.key,
    required this.productId,
    this.overlay = true,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(
      wishlistProvider.select((s) => s.value?.contains(productId) ?? false),
    );

    Future<void> toggle() async {
      final added = await ref.read(wishlistProvider.notifier).toggle(productId);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              added ? 'Added to wishlist' : 'Removed from wishlist',
            ),
            duration: const Duration(milliseconds: 1400),
          ),
        );
    }

    final icon = Icon(
      saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      size: size,
      color: saved
          ? AppColors.wishlist
          : (overlay ? AppColors.textSecondary : AppColors.textPrimary),
    );

    if (!overlay) {
      return IconButton(
        tooltip: saved ? 'Remove from wishlist' : 'Add to wishlist',
        onPressed: toggle,
        icon: icon,
      );
    }

    return Material(
      color: Colors.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: toggle,
        child: Padding(padding: const EdgeInsets.all(6), child: icon),
      ),
    );
  }
}
