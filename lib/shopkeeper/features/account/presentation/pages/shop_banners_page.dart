import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/media_picker.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/image_viewer.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';

/// "Shop banners": the photos customers swipe through at the top of the
/// shop page. Add new ones (camera / gallery, uploaded at once) or delete one.
/// Every change is saved to the server straight away.
class ShopBannersPage extends ConsumerStatefulWidget {
  const ShopBannersPage({super.key});

  @override
  ConsumerState<ShopBannersPage> createState() => _ShopBannersPageState();
}

class _ShopBannersPageState extends ConsumerState<ShopBannersPage> {
  /// What is being saved right now: 'add' or the URL being deleted.
  String? _busy;

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _add(ShopAccount account) async {
    final file = await pickMedia(
      context,
      kind: MediaKind.image,
      title: 'Add a shop banner',
    );
    if (file == null || !mounted) return;
    setState(() => _busy = 'add');
    try {
      await ref
          .read(shopAccountProvider.notifier)
          .update(account, bannerPaths: [file.path]);
      if (mounted) _toast('Banner added');
    } catch (e) {
      if (mounted) _toast(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _delete(ShopAccount account, String url) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this banner?'),
        content: const Text('Customers will no longer see it on your shop.'),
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
    if (ok != true || !mounted) return;
    setState(() => _busy = url);
    try {
      final saved = await ref
          .read(shopAccountProvider.notifier)
          .update(account, removeBannerUrls: [url]);
      if (!mounted) return;
      // The server is the truth: say so when it kept the banner.
      _toast(
        saved.bannerUrls.contains(url)
            ? 'The server did not delete this banner. Please try again later.'
            : 'Banner deleted',
      );
    } catch (e) {
      if (mounted) _toast(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(shopAccountProvider);
    final banners = account == null
        ? const <String>[]
        : (account.bannerUrls.isNotEmpty
              ? account.bannerUrls
              : [if (account.bannerUrl.isNotEmpty) account.bannerUrl]);
    final canAdd = account != null && banners.length < kMaxShopBanners;

    return Scaffold(
      appBar: AppBar(title: const Text('Shop banners')),
      floatingActionButton: canAdd
          ? FloatingActionButton.extended(
              onPressed: _busy != null ? null : () => _add(account),
              icon: _busy == 'add'
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_busy == 'add' ? 'Uploading…' : 'Add banner'),
            )
          : null,
      body: account == null
          ? const EmptyState(
              icon: Icons.storefront_outlined,
              title: 'No shop yet',
              message: 'Register your shop to add banners.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.screen,
                AppSpacing.screen,
                96,
              ),
              children: [
                Text(
                  'Wide photos customers swipe through at the top of your '
                  'shop page. The first one is also your shop card\'s cover. '
                  'Up to $kMaxShopBanners banners.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (banners.isEmpty)
                  const EmptyState(
                    icon: Icons.photo_library_outlined,
                    title: 'No banners yet',
                    message: 'Tap "Add banner" to upload your first one.',
                  ),
                for (var i = 0; i < banners.length; i++) ...[
                  _BannerTile(
                    url: banners[i],
                    isCover: i == 0,
                    deleting: _busy == banners[i],
                    onOpen: () => showImageGallery(
                      context,
                      banners,
                      initialIndex: i,
                      title: account.shopName,
                    ),
                    onDelete: _busy != null
                        ? null
                        : () => _delete(account, banners[i]),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
    );
  }
}

class _BannerTile extends StatelessWidget {
  final String url;
  final bool isCover;
  final bool deleting;
  final VoidCallback onOpen;
  final VoidCallback? onDelete;

  const _BannerTile({
    required this.url,
    required this.isCover,
    required this.deleting,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: AspectRatio(
        aspectRatio: 16 / 8,
        child: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              onTap: onOpen,
              child: AppNetworkImage(url: url),
            ),
            if (isCover)
              Positioned(
                left: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    'Cover',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 6,
              top: 6,
              child: deleting
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : IconButton.filled(
                      tooltip: 'Delete banner',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
