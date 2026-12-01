import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';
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
      wishlistProvider.select(
        (s) => s.value?.productIds.contains(productId) ?? false,
      ),
    );

    Future<void> showConflictDialog(DifferentShopWishlistException ex) async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Change Shop in Inquiry Bag?'),
          content: Text(
            'Aapki wishlist me me already "${ex.currentShopName}" ke products hain. '
            'Kya aap purani wishlist clear karke "${ex.newShopName}" ka product add karna chahte hain?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Clear & Add'),
            ),
          ],
        ),
      );

      if (confirm == true && context.mounted) {
        try {
          await ref
              .read(wishlistProvider.notifier)
              .toggle(productId, clearPrevious: true);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Wishlist updated with new shop items'),
                duration: Duration(milliseconds: 1400),
              ),
            );
        } catch (e) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }

    Future<void> toggle() async {
      try {
        final added = await ref
            .read(wishlistProvider.notifier)
            .toggle(productId);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                added ? 'Added to Inquiry Bag' : 'Removed from Inquiry Bag',
              ),
              duration: const Duration(milliseconds: 1400),
            ),
          );
      } on DifferentShopWishlistException catch (ex) {
        if (!context.mounted) return;
        await showConflictDialog(ex);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update wishlist: ${e.toString()}')),
        );
      }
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
