import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_demo_data.dart';

/// The shop's own catalogue. An API implementation will implement this later.
abstract class ShopProductRepository {
  Future<List<ShopProduct>> getProducts();
  Future<ShopProduct> save(ShopProduct product);
  Future<void> delete(String id);
}

/// MOCK — in-memory store seeded with demo products for the shop's category.
class MockShopProductRepository implements ShopProductRepository {
  final List<ShopProduct> _store;

  MockShopProductRepository({required String categoryId})
    : _store = ShopkeeperDemoData.productsFor(categoryId);

  static const _latency = Duration(milliseconds: 300);

  @override
  Future<List<ShopProduct>> getProducts() async {
    await Future<void>.delayed(_latency);
    return [..._store]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ShopProduct> save(ShopProduct product) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final i = _store.indexWhere((p) => p.id == product.id);
    if (i == -1) {
      _store.add(product);
    } else {
      _store[i] = product;
    }
    return product;
  }

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(_latency);
    _store.removeWhere((p) => p.id == id);
  }
}
