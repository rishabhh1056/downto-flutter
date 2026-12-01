import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/core/catalog/category.dart';

/// Real backend implementation of [CategoryRepository].
///  - `GET /categories`      top-level categories
///  - `GET /categories/:id`  one category with its `children` (subcategories)
///
/// Failures of the "extras" (one category's subcategories, shop counts) never
/// hide the categories themselves.
class ApiCategoryRepository implements CategoryRepository {
  final Dio _dio;
  final ShopApi _shops;

  const ApiCategoryRepository(this._dio, this._shops);

  @override
  Future<List<Category>> getCategories() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/categories');
      final data = res.data?['data'];
      final list = data is Map ? (data['categories'] as List? ?? const []) : [];
      final tops = <Map<String, dynamic>>[
        for (final c in list.whereType<Map>())
          if (c['parent'] == null && c['isActive'] != false && c['_id'] != null)
            Map<String, dynamic>.from(c),
      ];
      // Subcategories live on the detail endpoint; shop counts come from the
      // shop list. Everything loads in parallel; extras are best-effort.
      final details = Future.wait(
        tops.map((c) => _detail(c['_id'].toString()).catchError((_) => null)),
      );
      final shops = _shops.all().catchError((_) => <Vendor>[]);
      final detailList = await details;
      final shopList = await shops;
      return [
        for (var i = 0; i < tops.length; i++)
          _category(
            detailList[i] ?? tops[i],
            shopCount: shopList
                .where((s) => s.categoryId == tops[i]['_id'].toString())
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
      final shops = await _shops
          .all(categoryId: id)
          .catchError((_) => <Vendor>[]);
      return _category(json, shopCount: shops.length);
    } catch (e) {
      throw apiError(e);
    }
  }

  Future<Map<String, dynamic>?> _detail(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/categories/$id');
      final c = res.data?['data']?['category'];
      return c is Map ? Map<String, dynamic>.from(c) : null;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 404 || status == 400) return null;
      rethrow;
    }
  }

  static Category _category(Map<String, dynamic> json, {int shopCount = 0}) {
    final name = json['name']?.toString() ?? '';
    final image = json['image']?.toString() ?? '';
    return Category(
      id: json['_id'].toString(),
      name: name,
      iconKey: _iconKey(name),
      imageUrl: image.startsWith('http') ? image : null,
      subcategories: [
        for (final c
            in (json['children'] as List? ?? const []).whereType<Map>())
          if (c['isActive'] != false && c['_id'] != null)
            Subcategory(
              id: c['_id'].toString(),
              name: c['name']?.toString() ?? '',
            ),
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
