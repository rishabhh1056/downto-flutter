import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'product_mock_data.dart';

abstract class ProductRepository {
  /// Filtered + sorted list (search query, category, vendor, price, city).
  Future<List<Product>> getProducts(ProductFilter filter);
  Future<Product?> getProductById(String id);
  Future<List<Product>> getProductsByIds(Iterable<String> ids);
  Future<List<Product>> getTrending({int limit = 10});
  Future<List<Product>> getFeatured({int limit = 10});
  Future<List<Product>> getLatest({int limit = 10});
  Future<List<Product>> getSimilar(Product product, {int limit = 8});
}

class MockProductRepository implements ProductRepository {
  const MockProductRepository();

  static const _latency = Duration(milliseconds: 300);
  List<Product> get _all => ProductMockData.products;

  @override
  Future<List<Product>> getProducts(ProductFilter filter) async {
    await Future<void>.delayed(_latency);
    return applyFilter(_all, filter);
  }

  /// Pure filtering/sorting so it can be reused (e.g. by search) and tested.
  static List<Product> applyFilter(List<Product> source, ProductFilter f) {
    final q = f.query.trim().toLowerCase();
    final result = source.where((p) {
      if (f.categoryId != null && p.categoryId != f.categoryId) return false;
      if (f.subcategoryId != null && p.subcategoryId != f.subcategoryId) {
        return false;
      }
      if (f.vendorId != null && p.vendorId != f.vendorId) return false;
      if (f.city != null && p.city != f.city) return false;
      if (f.priceRange != null && !f.priceRange!.contains(p.price)) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack = '${p.name} ${p.vendorName} ${p.description} ${p.city}'
            .toLowerCase();
        if (!q.split(RegExp(r'\s+')).every(haystack.contains)) return false;
      }
      return true;
    }).toList();

    switch (f.sort) {
      case ProductSort.relevance:
        if (q.isNotEmpty) {
          // Name matches first.
          result.sort((a, b) {
            final am = a.name.toLowerCase().contains(q) ? 0 : 1;
            final bm = b.name.toLowerCase().contains(q) ? 0 : 1;
            return am.compareTo(bm);
          });
        }
      case ProductSort.newest:
        result.sort((a, b) => b.listedAt.compareTo(a.listedAt));
      case ProductSort.priceLowToHigh:
        result.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHighToLow:
        result.sort((a, b) => b.price.compareTo(a.price));
    }
    return result;
  }

  @override
  Future<Product?> getProductById(String id) async {
    await Future<void>.delayed(_latency);
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Product>> getProductsByIds(Iterable<String> ids) async {
    await Future<void>.delayed(_latency);
    final wanted = ids.toSet();
    return _all.where((p) => wanted.contains(p.id)).toList();
  }

  @override
  Future<List<Product>> getTrending({int limit = 10}) async {
    await Future<void>.delayed(_latency);
    return _all.where((p) => p.isTrending).take(limit).toList();
  }

  @override
  Future<List<Product>> getFeatured({int limit = 10}) async {
    await Future<void>.delayed(_latency);
    return _all.where((p) => p.isFeatured).take(limit).toList();
  }

  @override
  Future<List<Product>> getLatest({int limit = 10}) async {
    await Future<void>.delayed(_latency);
    final sorted = [..._all]..sort((a, b) => b.listedAt.compareTo(a.listedAt));
    return sorted.take(limit).toList();
  }

  @override
  Future<List<Product>> getSimilar(Product product, {int limit = 8}) async {
    await Future<void>.delayed(_latency);
    return _all
        .where((p) => p.id != product.id && p.categoryId == product.categoryId)
        .take(limit)
        .toList();
  }
}
