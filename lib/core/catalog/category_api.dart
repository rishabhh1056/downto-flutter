import 'package:dio/dio.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/network/api_error.dart';

/// Categories and their subcategories from the backend (shared by both
/// dashboards, so no dropdown has to use a hard-coded list):
///  - `GET /categories`      top-level categories
///  - `GET /categories/:id`  one category with its `children` (subcategories)
///
/// A failing detail call never hides the categories themselves: that
/// category just comes without subcategories.
class CategoryApi {
  final Dio _dio;

  const CategoryApi(this._dio);

  /// Every active top-level category with its subcategories.
  Future<List<Category>> fetchTree() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/categories');
      final data = res.data?['data'];
      final list = data is Map ? (data['categories'] as List? ?? const []) : [];
      final tops = <Map<String, dynamic>>[
        for (final c in list.whereType<Map>())
          if (c['parent'] == null && c['isActive'] != false && c['_id'] != null)
            Map<String, dynamic>.from(c),
      ];
      final details = await Future.wait(
        tops.map((c) => _detail(c['_id'].toString()).catchError((_) => null)),
      );
      return [
        for (var i = 0; i < tops.length; i++) parse(details[i] ?? tops[i]),
      ];
    } catch (e) {
      throw apiError(e);
    }
  }

  /// One category with its subcategories, or null when it does not exist.
  Future<Category?> fetchOne(String id) async {
    try {
      final json = await _detail(id);
      return json == null ? null : parse(json);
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

  static Category parse(Map<String, dynamic> json) {
    final name = json['name']?.toString() ?? '';
    final image = json['image']?.toString() ?? '';
    return Category(
      id: json['_id'].toString(),
      name: name,
      iconKey: iconKeyFor(name),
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
    );
  }

  /// Picks an icon/tint for a category name (the API has no icon field).
  static String iconKeyFor(String name) {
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
