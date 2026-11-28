import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';

/// Error with a user-presentable message (screens show their own retry UI).
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Maps a Dio failure to [ApiException].
ApiException apiError(Object e) {
  if (e is ApiException) return e;
  if (e is DioException) {
    final data = e.response?.data;
    final message = data is Map ? data['message'] as String? : null;
    if (message != null && message.isNotEmpty) return ApiException(message);
    if (e.response == null) {
      return const ApiException(
        'Could not reach the server. Check your internet and try again.',
      );
    }
  }
  return const ApiException('Something went wrong. Please try again.');
}

/// Shop endpoints:
///  - `GET /shops` (paginated)           all shops
///  - `GET /shops/:id`                   one shop
///  - `GET /shops/subcategory/:id`       shops dealing in a subcategory
class ShopApi {
  final Dio _dio;

  const ShopApi(this._dio);

  Future<List<Vendor>> all({String? categoryId}) async {
    final shops = <Vendor>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/shops',
          queryParameters: {'page': page, 'limit': 50},
        );
        final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
        for (final s in (data['shops'] as List? ?? const [])) {
          shops.add(_vendor(s as Map<String, dynamic>));
        }
        pages = (data['pagination']?['pages'] as num?)?.toInt() ?? 1;
        page++;
      } while (page <= pages && page <= 20);
    } catch (e) {
      throw apiError(e);
    }
    // Filter here too so it is correct even if the server ignores the query.
    return categoryId == null
        ? shops
        : shops.where((v) => v.categoryId == categoryId).toList();
  }

  Future<Vendor?> byId(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/shops/$id');
      final shop = res.data?['data']?['shop'];
      return shop is Map<String, dynamic> ? _vendor(shop) : null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw apiError(e);
    }
  }

  Future<List<Vendor>> bySubcategory(String subcategoryId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/shops/subcategory/$subcategoryId',
      );
      final list = res.data?['data']?['shops'] as List? ?? const [];
      return [
        for (final s in list)
          _vendor(s as Map<String, dynamic>, subcategoryId: subcategoryId),
      ];
    } catch (e) {
      throw apiError(e);
    }
  }

  static Vendor _vendor(Map<String, dynamic> json, {String? subcategoryId}) {
    final address = json['address'] as Map<String, dynamic>? ?? const {};
    final owner = json['owner'] as Map<String, dynamic>? ?? const {};
    final category = json['category'] as Map<String, dynamic>?;
    final hours = json['openingHours'] as Map<String, dynamic>? ?? const {};
    final phone = owner['phone']?.toString() ?? '';
    return Vendor(
      id: json['_id'] as String,
      shopName: json['name'] as String? ?? '',
      // No shop images in the API yet: use the category image as the cover.
      bannerUrl: category?['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      categoryId: category?['_id'] as String? ?? '',
      categoryName: category?['name'] as String? ?? '',
      subcategoryIds: subcategoryId == null ? const [] : [subcategoryId],
      addressLine: address['line']?.toString() ?? '',
      area: address['area']?.toString() ?? '',
      city: address['city']?.toString() ?? '',
      state: address['state']?.toString() ?? '',
      pincode: address['pincode']?.toString() ?? '',
      phone: phone,
      whatsapp: phone,
      isVerified: json['status'] == 'active',
      openHours: _hours(hours),
    );
  }

  /// "Mon–Sat · 09:00 – 21:00"
  static String _hours(Map<String, dynamic> h) {
    final open = h['open'] as String?;
    final close = h['close'] as String?;
    if (open == null || close == null) return '';
    final days = (h['days'] as List? ?? const []).cast<String>();
    final range = days.isEmpty
        ? ''
        : days.length == 1
        ? '${days.first} · '
        : '${days.first}–${days.last} · ';
    return '$range$open – $close';
  }
}

/// Real backend implementation of [VendorRepository].
class ApiVendorRepository implements VendorRepository {
  final ShopApi _api;

  const ApiVendorRepository(this._api);

  @override
  Future<List<Vendor>> getVendors() => _api.all();

  /// The API has no "featured" flag yet: the first shops are featured.
  @override
  Future<List<Vendor>> getFeaturedVendors() async =>
      (await _api.all()).take(6).toList();

  @override
  Future<List<Vendor>> getVendorsByCategory(
    String categoryId, {
    String? subcategoryId,
    String? nearCity,
  }) async {
    final shops = subcategoryId == null
        ? await _api.all(categoryId: categoryId)
        : await _api.bySubcategory(subcategoryId);
    final city = nearCity?.toLowerCase();
    int rank(Vendor v) => v.city.toLowerCase() == city ? 0 : 1;
    return shops..sort((a, b) => rank(a).compareTo(rank(b)));
  }

  @override
  Future<Vendor?> getVendorById(String id) => _api.byId(id);

  @override
  Future<List<Vendor>> searchVendors(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return (await _api.all())
        .where(
          (v) =>
              v.shopName.toLowerCase().contains(q) ||
              v.categoryName.toLowerCase().contains(q) ||
              v.city.toLowerCase().contains(q) ||
              v.area.toLowerCase().contains(q),
        )
        .toList();
  }
}
