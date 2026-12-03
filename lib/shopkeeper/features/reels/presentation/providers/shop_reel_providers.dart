import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/data/shop_reel_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/domain/shop_reel.dart';

/// Re-created after any login / logout (the shop comes from the token).
final shopReelRepositoryProvider = Provider<ShopReelRepository>((ref) {
  ref.watch(sessionEpochProvider);
  return ApiShopReelRepository(ref.watch(dioProvider));
});

class ShopReelsNotifier extends AsyncNotifier<List<ShopReel>> {
  @override
  Future<List<ShopReel>> build() =>
      ref.watch(shopReelRepositoryProvider).getMyReels();

  /// Uploads a reel; on success the list is reloaded from the server so it
  /// shows exactly what was stored (video URL, thumbnail).
  Future<void> upload({
    required String videoPath,
    String caption = '',
    String? productId,
    void Function(double progress)? onProgress,
  }) async {
    await ref
        .read(shopReelRepositoryProvider)
        .upload(
          videoPath: videoPath,
          caption: caption,
          productId: productId,
          onProgress: onProgress,
        );
    ref.invalidateSelf();
    await future;
  }

  Future<void> delete(String id) async {
    await ref.read(shopReelRepositoryProvider).delete(id);
    state = AsyncData([
      for (final r in state.value ?? const <ShopReel>[])
        if (r.id != id) r,
    ]);
  }
}

final shopReelsProvider =
    AsyncNotifierProvider<ShopReelsNotifier, List<ShopReel>>(
      ShopReelsNotifier.new,
    );
