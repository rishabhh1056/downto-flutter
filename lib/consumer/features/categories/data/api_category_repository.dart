import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/catalog/category.dart';

/// Real backend implementation of [CategoryRepository].
///  - `GET /categories`      top-level categories
///  - `GET /categories/:id`  one category with its `children` (subcategories)
class ApiCategoryRepository implements CategoryRepository {
  final Dio _dio;
  final ShopApi _shops;

  const ApiCategoryRepository(this._dio, this._shops);

  @override
  Future<List<Category>> getCategories() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/categories');
      final list = res.data?['data']?['categories'] as List? ?? const [];
      final tops = [
        for (final c in list.cast<Map<String, dynamic>>())
          if (c['parent'] == null && c['isActive'] != false) c,
      ];
      // Subcategories live on the detail endpoint; shop counts come from the
      // shop list. Everything loads in parallel.
      final results = await Future.wait([
        Future.wait(tops.map((c) => _detail(c['_id'] as String))),
        _shops.all(),
      ]);
      final details = results[0] as List<Map<String, dynamic>?>;
      final shops = results[1] as List;
      return [
        for (var i = 0; i < tops.length; i++)
          _category(
            details[i] ?? tops[i],
            shopCount: shops
                .where((s) => s.categoryId == tops[i]['_id'])
                .length,
          ),
      ];
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<Category?> getCategoryById(String id) async {
    try {
      final json = await _detail(id);
      if (json == null) return null;
      final shops = await _shops.all(categoryId: id);
      return _category(json, shopCount: shops.length);
    } catch (e) {
      throw apiError(e);
    }
  }

  Future<Map<String, dynamic>?> _detail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/categories/$id');
      final c = res.data?['data']?['category'];
      return c is Map<String, dynamic> ? c : null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  static Category _category(Map<String, dynamic> json, {int shopCount = 0}) {
    final name = json['name'] as String? ?? '';
    final children = json['children'] as List? ?? const [];
    return Category(
      id: json['_id'] as String,
      name: name,
      iconKey: _iconKey(name),
      imageUrl: json['image'] as String?,
      subcategories: [
        for (final c in children.cast<Map<String, dynamic>>())
          if (c['isActive'] != false)
            Subcategory(id: c['_id'] as String, name: c['name'] as String),
      ],
      shopCount: shopCount,
    );
  }

  /// Picks an icon/tint for a category name (the API has no icon field).
  static String _iconKey(String name) {
    final n = name.toLowerCase();
    const keys = {
      'electronic': 'electronics',
      'mobile': 'electronics',
      'fashion': 'fashion',
      'cloth': 'fashion',
      'home': 'home',
      'furniture': 'home',
      'beauty': 'beauty',
      'grocer': 'grocery',
      'automotive': 'automotive',
      'vehicle': 'automotive',
      'construction': 'construction',
      'hardware': 'construction',
      'sport': 'sports',
    };
    for (final e in keys.entries) {
      if (n.contains(e.key)) return e.value;
    }
    return 'default';
  }
}
