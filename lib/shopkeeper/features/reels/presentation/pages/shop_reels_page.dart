import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/domain/shop_reel.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/providers/shop_reel_providers.dart';

/// "My reels": the shop's uploaded reels with views / likes, delete, and a
/// button to upload a new one.
class ShopReelsPage extends ConsumerWidget {
  const ShopReelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(shopReelsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My reels')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.shopkeeperReelUpload),
        icon: const Icon(Icons.video_call_rounded),
        label: const Text('Upload reel'),
      ),
      body: AsyncValueView<List<ShopReel>>(
        value: reels,
        onRetry: () => ref.invalidate(shopReelsProvider),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.smart_display_outlined,
                title: 'No reels yet',
                message:
                    'Short videos of your products help customers find your shop.',
                actionLabel: 'Upload your first reel',
                onAction: () => context.push(AppRoutes.shopkeeperReelUpload),
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(shopReelsProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.screen,
                    AppSpacing.screen,
                    96, // room for the button
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) => _ReelTile(reel: list[i]),
                ),
              ),
      ),
    );
  }
}

class _ReelTile extends ConsumerWidget {
  final ShopReel reel;

  const _ReelTile({required this.reel});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this reel?'),
        content: const Text(
          'Customers will no longer see it. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(shopReelsProvider.notifier).delete(reel.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Reel deleted')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Portrait thumbnail with a play badge.
          SizedBox(
            width: 72,
            height: 108,
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    url: reel.thumbnailUrl,
                    fallbackIcon: Icons.smart_display_outlined,
                  ),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reel.caption.isEmpty ? 'No caption' : reel.caption,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: reel.caption.isEmpty
                      ? AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textMuted,
                        )
                      : AppTextStyles.titleSmall,
                ),
                if (reel.productName != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          reel.productName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text('${reel.views}', style: AppTextStyles.bodySmall),
                    const SizedBox(width: AppSpacing.md),
                    const Icon(
                      Icons.favorite_border_rounded,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text('${reel.likesCount}', style: AppTextStyles.bodySmall),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.date(reel.createdAt),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete reel',
            onPressed: () => _confirmDelete(context, ref),
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}
