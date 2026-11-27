import 'package:nukkad_mart/consumer/features/products/data/product_mock_data.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_mock_data.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_catalog.dart';

/// Contract the UI depends on. An API implementation will implement this
/// same interface later; providers swap the implementation, widgets don't change.
abstract class CategoryRepository {
  Future<List<Category>> getCategories();
  Future<Category?> getCategoryById(String id);
}

/// Mock implementation backed by local data.
class MockCategoryRepository implements CategoryRepository {
  const MockCategoryRepository();

  static const _latency = Duration(milliseconds: 250);

  List<Category> _withCounts() {
    return CategoryCatalog.categories
        .map(
          (c) => c.copyWith(
            productCount: ProductMockData.products
                .where((p) => p.categoryId == c.id)
                .length,
            shopCount: VendorMockData.vendors
                .where((v) => v.categoryId == c.id)
                .length,
          ),
        )
        .toList();
  }

  @override
  Future<List<Category>> getCategories() async {
    await Future<void>.delayed(_latency);
    return _withCounts();
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    await Future<void>.delayed(_latency);
    for (final c in _withCounts()) {
      if (c.id == id) return c;
    }
    return null;
  }
}
