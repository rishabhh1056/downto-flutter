import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/products/data/shop_product_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';

/// Re-created when a different shop is registered (new id / category).
final shopProductRepositoryProvider = Provider<ShopProductRepository>((ref) {
  final key = ref.watch(
    shopAccountProvider.select((a) => (a?.id, a?.categoryId)),
  );
  final dio = ref.watch(dioProvider);
  final shopId = key.$1;
  if (shopId != null && shopId.isNotEmpty) {
    return ApiShopProductRepository(dio, shopId);
  }
  return MockShopProductRepository(categoryId: key.$2 ?? '');
});

class ShopProductsNotifier extends AsyncNotifier<List<ShopProduct>> {
  @override
  Future<List<ShopProduct>> build() =>
      ref.watch(shopProductRepositoryProvider).getProducts();

  List<ShopProduct> get _current => state.value ?? const [];

  Future<void> save(ShopProduct product, {String? imagePath}) async {
    final saved = await ref
        .read(shopProductRepositoryProvider)
        .save(product, imagePath: imagePath);
    final list = [..._current];
    final i = list.indexWhere((p) => p.id == saved.id);
    i == -1 ? list.insert(0, saved) : list[i] = saved;
    state = AsyncData(list);
    // A new photo: reload so the list shows the image URL the server stored.
    if (imagePath != null && saved.imageUrls.isEmpty) ref.invalidateSelf();
  }

  Future<void> setActive(String id, bool active) async {
    final product = _current.where((p) => p.id == id).firstOrNull;
    if (product == null) return;
    await save(product.copyWith(isActive: active));
  }

  Future<void> delete(String id) async {
    await ref.read(shopProductRepositoryProvider).delete(id);
    state = AsyncData(_current.where((p) => p.id != id).toList());
  }
}

final shopProductsProvider =
    AsyncNotifierProvider<ShopProductsNotifier, List<ShopProduct>>(
      ShopProductsNotifier.new,
    );

final shopProductByIdProvider = Provider.family<ShopProduct?, String>((
  ref,
  id,
) {
  return ref
      .watch(shopProductsProvider)
      .value
      ?.where((p) => p.id == id)
      .firstOrNull;
});
