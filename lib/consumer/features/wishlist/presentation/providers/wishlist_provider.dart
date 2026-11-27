import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/wishlist/data/wishlist_repository.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => LocalWishlistRepository(ref.watch(sharedPreferencesProvider)),
);

/// Set of wishlisted product IDs. Updates optimistically, then persists.
class WishlistNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() => ref.watch(wishlistRepositoryProvider).getIds();

  bool contains(String productId) => state.value?.contains(productId) ?? false;

  /// Returns true when the product is now in the wishlist.
  Future<bool> toggle(String productId) async {
    final repo = ref.read(wishlistRepositoryProvider);
    final current = {...?state.value};
    final adding = !current.contains(productId);

    adding ? current.add(productId) : current.remove(productId);
    state = AsyncData(current);

    adding ? await repo.add(productId) : await repo.remove(productId);
    return adding;
  }
}

final wishlistProvider = AsyncNotifierProvider<WishlistNotifier, Set<String>>(
  WishlistNotifier.new,
);

/// Wishlisted products, in the same order as the catalogue.
final wishlistProductsProvider = FutureProvider<List<Product>>((ref) async {
  final ids = await ref.watch(wishlistProvider.future);
  if (ids.isEmpty) return const [];
  return ref.watch(productRepositoryProvider).getProductsByIds(ids);
});

final wishlistCountProvider = Provider<int>(
  (ref) => ref.watch(wishlistProvider).value?.length ?? 0,
);
