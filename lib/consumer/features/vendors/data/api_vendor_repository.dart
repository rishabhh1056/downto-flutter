import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';

/// Error with a user-presentable message (screens show their own retry UI).
class ApiException implements Exception {
  final String message;

  /// HTTP status when the server answered (null for network / parsing errors).
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// First human-readable message in an error body. The backend sends
/// `{success:false, message}`; validation errors also carry `errors:[{message}]`.
String? _serverMessage(Object? data) {
  if (data is! Map) return null;
  final message = data['message'];
  if (message is String && message.isNotEmpty) {
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty && errors.first is Map) {
      final detail = (errors.first as Map)['message'];
      if (detail is String && detail.isNotEmpty) return '$message: $detail';
    }
    return message;
  }
  return null;
}

/// Maps any failure (Dio / parsing) to an [ApiException] with a clear message.
ApiException apiError(Object e) {
  if (e is ApiException) return e;
  // Debug builds only: show the real cause (parsing bug / HTTP status / body)
  // instead of just the friendly message.
  assert(() {
    final status = e is DioException ? e.response?.statusCode : null;
    final body = e is DioException ? e.response?.data : null;
    // ignore: avoid_print
    print('[api] $e ${status ?? ''} ${body ?? ''}');
    return true;
  }());
  if (e is DioException) {
    final status = e.response?.statusCode;
    final message = _serverMessage(e.response?.data);
    if (status == 401) {
      return ApiException(
        'Your session has expired. Please log in again.',
        statusCode: status,
      );
    }
    if (message != null) return ApiException(message, statusCode: status);
    if (e.response == null) {
      final timedOut =
          e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout;
      return ApiException(
        timedOut
            ? 'The server is taking too long to respond. Please try again.'
            : 'Could not reach the server. Check your internet and try again.',
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        'Server problem ($status). Please try again in a moment.',
        statusCode: status,
      );
    }
    return ApiException('Request failed ($status).', statusCode: status);
  }
  // Not a network error: the response had an unexpected shape (a bug on one
  // side). Keep the type so it is easy to spot in a report.
  return ApiException('Unexpected data from the server (${e.runtimeType}).');
}

/// Shop endpoints:
///  - `GET /shops` (paginated)  all shops (each with its `subcategories`)
///  - `GET /shops/:id`          one shop
///
/// `GET /shops/subcategory/:id` is NOT used: it returns every shop of the
/// parent category (backend bug), so subcategory lists are filtered here from
/// each shop's own `subcategories`.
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
        final data = res.data?['data'];
        if (data is! Map) break;
        for (final s in (data['shops'] as List? ?? const [])) {
          // One malformed shop must never hide all the others.
          final vendor = s is Map
              ? tryParse(Map<String, dynamic>.from(s))
              : null;
          if (vendor != null) shops.add(vendor);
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
      return shop is Map ? _vendor(Map<String, dynamic>.from(shop)) : null;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // 404 = unknown id; 400 = malformed id ("Invalid _id").
      if (status == 404 || status == 400) return null;
      throw apiError(e);
    } catch (e) {
      throw apiError(e);
    }
  }

  Future<List<Vendor>> bySubcategory(String subcategoryId) async => [
    for (final v in await all())
      if (v.subcategoryIds.contains(subcategoryId)) v,
  ];

  /// Parses one shop, or null when it is unusable (no id).
  static Vendor? tryParse(Map<String, dynamic> json) {
    try {
      return _vendor(json);
    } catch (_) {
      return null;
    }
  }

  static String _str(Object? v) => v == null ? '' : v.toString();

  /// Shop banner image (registered as `detailimage`; the key may come back as
  /// `detailImage` / `bannerImage`), or null.
  static String? _banner(Map<String, dynamic> json) {
    for (final key in ['detailimage', 'detailImage', 'bannerImage']) {
      final s = _str(json[key]);
      if (s.startsWith('http')) return s;
    }
    return null;
  }

  /// Coordinates if the API sends any: `latitude`/`longitude`, `lat`/`lng`,
  /// or a GeoJSON `location.coordinates` = [lng, lat].
  static ({double lat, double lng})? _coords(Map<String, dynamic> json) {
    double? num0(Object? v) =>
        v is num ? v.toDouble() : double.tryParse(_str(v));
    final lat = num0(json['latitude'] ?? json['lat']);
    final lng = num0(json['longitude'] ?? json['lng']);
    if (lat != null && lng != null) return (lat: lat, lng: lng);
    final loc = json['location'];
    if (loc is Map) {
      final c = loc['coordinates'];
      if (c is List && c.length >= 2) {
        final lo = num0(c[0]);
        final la = num0(c[1]);
        if (la != null && lo != null) return (lat: la, lng: lo);
      }
      final la = num0(loc['latitude'] ?? loc['lat']);
      final lo = num0(loc['longitude'] ?? loc['lng']);
      if (la != null && lo != null) return (lat: la, lng: lo);
    }
    return null;
  }

  /// Website / Instagram link, or null when empty.
  static String? _link(Object? v) {
    final s = _str(v).trim();
    return s.isEmpty ? null : s;
  }

  /// Shop logo URL, or null (the API sends "" until a logo is uploaded).
  static String? _logo(Object? v) {
    final s = _str(v);
    return s.startsWith('http') ? s : null;
  }

  static Map<String, dynamic> _map(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : const {};

  static Vendor _vendor(Map<String, dynamic> json) {
    final address = _map(json['address']);
    final owner = _map(json['owner']);
    // Older / partial records: `category` may be null or a bare id string.
    final category = _map(json['category']);
    final phone = _str(owner['phone']);
    final whatsapp = _str(json['whatsAppNumber']);
    return Vendor(
      id: _str(json['_id']).isNotEmpty
          ? _str(json['_id'])
          : throw const FormatException('shop without _id'),
      shopName: _str(json['name']),
      logoUrl: _logo(json['image']),
      colorHex: ShopTheme.normalize(_str(json['color'])),
      // No shop cover image in the API: use the category image as the cover.
      // Shop's own banner (`detailimage`), else the category image as cover.
      bannerUrl: _banner(json) ?? _str(category['image']),
      latitude: _coords(json)?.lat,
      longitude: _coords(json)?.lng,
      website: _link(json['website']),
      instagram: _link(json['instagram']),
      description: _str(json['description']),
      categoryId: _str(category['_id']),
      categoryName: _str(category['name']),
      subcategoryIds: {
        for (final s in (json['subcategories'] as List? ?? const []))
          if (s is Map) _str(s['_id']) else _str(s),
      }.where((id) => id.isNotEmpty).toList(),
      area: _str(address['area']),
      city: _str(address['city']),
      state: _str(address['state']),
      pincode: _str(address['pincode']),
      phone: phone,
      whatsapp: whatsapp.isNotEmpty ? whatsapp : phone,
      isVerified: json['status'] == 'active',
      openHours: _hours(json['openingHours']),
    );
  }

  /// "Mon–Sat · 09:00 – 21:00" (some shops store free text instead).
  static String _hours(Object? raw) {
    if (raw is String) return raw;
    final h = _map(raw);
    final open = _str(h['open']);
    final close = _str(h['close']);
    if (open.isEmpty || close.isEmpty) return '';
    final days = [for (final d in (h['days'] as List? ?? const [])) _str(d)];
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
        : (await _api.bySubcategory(
            subcategoryId,
          )).where((v) => v.categoryId == categoryId).toList();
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
