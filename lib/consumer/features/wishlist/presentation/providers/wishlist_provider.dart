import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/wishlist/data/wishlist_repository.dart';
import 'package:nukkad_mart/consumer/features/wishlist/data/api_wishlist_repository.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => ApiWishlistRepository(ref.watch(dioProvider)),
);

/// State notifier for Wishlist data (Shop details, Items, Total count).
class WishlistNotifier extends AsyncNotifier<WishlistData> {
  @override
  Future<WishlistData> build() async {
    return ref.watch(wishlistRepositoryProvider).getWishlist();
  }

  bool contains(String productId) {
    return state.value?.productIds.contains(productId) ?? false;
  }

  /// Toggle product in wishlist. Throws [DifferentShopWishlistException] if product
  /// belongs to another shop and [clearPrevious] is false.
  Future<bool> toggle(String productId, {bool clearPrevious = false}) async {
    final repo = ref.read(wishlistRepositoryProvider);
    final isAlreadySaved = contains(productId);

    if (isAlreadySaved) {
      await repo.remove(productId);
    } else {
      await repo.add(productId, clearPrevious: clearPrevious);
    }

    // Refresh state from backend
    ref.invalidateSelf();
    await future;

    return !isAlreadySaved;
  }

  /// Clears all items in the wishlist.
  Future<void> clear() async {
    final repo = ref.read(wishlistRepositoryProvider);
    await repo.clearWishlist();
    state = const AsyncData(WishlistData());
  }

  /// Sends inquiry for all wishlist items or specific product IDs.
  Future<void> sendInquiry({
    required String name,
    required String phone,
    required String city,
    required String message,
    List<String>? productIds,
  }) async {
    final repo = ref.read(wishlistRepositoryProvider);
    await repo.sendInquiryFromWishlist(
      name: name,
      phone: phone,
      city: city,
      message: message,
      productIds: productIds,
    );
  }
}

final wishlistProvider = AsyncNotifierProvider<WishlistNotifier, WishlistData>(
  WishlistNotifier.new,
);

/// List of products in the wishlist.
final wishlistProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  return ref.watch(wishlistProvider).whenData((data) => data.products);
});

/// Wishlist Shop Details provider.
final wishlistShopProvider = Provider<WishlistShop?>((ref) {
  return ref.watch(wishlistProvider).value?.shop;
});

/// Total number of items in wishlist.
final wishlistCountProvider = Provider<int>(
  (ref) => ref.watch(wishlistProvider).value?.totalItems ?? 0,
);
