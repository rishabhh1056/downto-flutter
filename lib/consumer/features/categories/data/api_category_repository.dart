import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_api.dart';

/// Real backend implementation of [CategoryRepository]: the category tree
/// comes from the shared [CategoryApi]; the shop count of each category is
/// added from the shop list (best effort: a failure there never hides the
/// categories).
class ApiCategoryRepository implements CategoryRepository {
  final CategoryApi _api;
  final ShopApi _shops;

  ApiCategoryRepository(Dio dio, this._shops) : _api = CategoryApi(dio);

  @override
  Future<List<Category>> getCategories() async {
    final tree = _api.fetchTree();
    final shops = _shops.all().catchError((_) => <Vendor>[]);
    final categories = await tree;
    final shopList = await shops;
    return [
      for (final c in categories)
        c.copyWith(
          shopCount: shopList.where((s) => s.categoryId == c.id).length,
        ),
    ];
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    final category = await _api.fetchOne(id);
    if (category == null) return null;
    final shops = await _shops
        .all(categoryId: id)
        .catchError((_) => <Vendor>[]);
    return category.copyWith(shopCount: shops.length);
  }
}
