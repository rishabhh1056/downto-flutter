import 'package:dio/dio.dart';
import 'package:nukkad_mart/core/utils/image_urls.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';

/// Real backend implementation of [ProductRepository].
///
/// The API only exposes products per shop
/// (`GET /shops/:id/products?page=&limit=`), so every other query (all
/// products, by id, similar...) is built from the shops' products. Results are
/// cached briefly so opening a product after its shop page is instant.
class ApiProductRepository implements ProductRepository {
  static const _ttl = Duration(minutes: 2);

  final Dio _dio;
  final ShopApi _shops;
  final Map<String, ({DateTime at, List<Product> items})> _cache = {};

  ApiProductRepository(this._dio, this._shops);

  /// Active products of one shop (all pages).
  Future<List<Product>> _shopProducts(String shopId) async {
    final hit = _cache[shopId];
    if (hit != null && DateTime.now().difference(hit.at) < _ttl) {
      return hit.items;
    }
    final items = <Product>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/shops/$shopId/products',
          queryParameters: {'page': page, 'limit': 50},
        );
        final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
        final shop = data['shop'] as Map<String, dynamic>? ?? const {};
        for (final p in (data['products'] as List? ?? const [])) {
          final product = _product(p as Map<String, dynamic>, shop);
          if (product != null) items.add(product);
        }
        pages = (data['pagination']?['pages'] as num?)?.toInt() ?? 1;
        page++;
      } while (page <= pages && page <= 20);
    } catch (e) {
      throw apiError(e);
    }
    _cache[shopId] = (at: DateTime.now(), items: items);
    return items;
  }

  /// Products of every shop (one failing shop does not hide the others).
  Future<List<Product>> _allProducts() async {
    final shops = await _shops.all();
    final lists = await Future.wait(
      shops.map((s) => _shopProducts(s.id).catchError((_) => <Product>[])),
    );
    return [for (final l in lists) ...l];
  }

  @override
  Future<List<Product>> getProducts(ProductFilter filter) async {
    final source = filter.vendorId != null
        ? await _shopProducts(filter.vendorId!)
        : await _allProducts();
    return MockProductRepository.applyFilter(source, filter);
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/products/$id');
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      final json = data['product'] as Map<String, dynamic>?;
      if (json == null) return null;
      final shop = json['shop'] is Map<String, dynamic>
          ? json['shop'] as Map<String, dynamic>
          : const <String, dynamic>{};
      return _product(json, shop);
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<List<Product>> getProductsByIds(Iterable<String> ids) async {
    final wanted = ids.toSet();
    if (wanted.isEmpty) return const [];
    return (await _allProducts()).where((p) => wanted.contains(p.id)).toList();
  }

  // The API has no trending / featured flags: show the newest products.
  @override
  Future<List<Product>> getTrending({int limit = 10}) =>
      getLatest(limit: limit);

  @override
  Future<List<Product>> getFeatured({int limit = 10}) =>
      getLatest(limit: limit);

  @override
  Future<List<Product>> getLatest({int limit = 10}) async {
    final all = [...await _allProducts()]
      ..sort((a, b) => b.listedAt.compareTo(a.listedAt));
    return all.take(limit).toList();
  }

  @override
  Future<List<Product>> getSimilar(Product product, {int limit = 8}) async {
    return (await _allProducts())
        .where(
          (p) =>
              p.id != product.id &&
              (p.subcategoryId == product.subcategoryId ||
                  p.categoryId == product.categoryId),
        )
        .take(limit)
        .toList();
  }

  static String? _id(Object? v) =>
      v is Map ? v['_id'] as String? : v as String?;

  static Product? _product(
    Map<String, dynamic> json,
    Map<String, dynamic> shop,
  ) {
    if (json['isActive'] == false) return null;
    final shopCategoryId = _id(shop['category']) ?? '';
    // The product's `category` is the shop's subcategory (e.g. Smartphones);
    // an explicit `subcategory` wins when the backend fills it.
    final productCategoryId = _id(json['category']) ?? '';
    final explicitSub = _id(json['subcategory']);
    final categoryId = explicitSub != null && productCategoryId.isNotEmpty
        ? productCategoryId
        : shopCategoryId;
    final subcategoryId = explicitSub ?? productCategoryId;

    final images = parseImageUrls(json, const ['image', 'images']);
    final specs = <ProductSpec>[];
    for (final group in (json['specifications'] as List? ?? const [])) {
      if (group is Map) {
        if (group.containsKey('title') || group.containsKey('value')) {
          specs.add(
            ProductSpec('${group['title'] ?? ''}', '${group['value'] ?? ''}'),
          );
        } else {
          group.forEach((k, v) => specs.add(ProductSpec('$k', '$v')));
        }
      }
    }
    final address = shop['address'] as Map<String, dynamic>? ?? const {};
    final price = (json['sellingPrice'] as num?)?.toDouble() ?? 0;
    final mrp = (json['mrp'] as num?)?.toDouble();
    return Product(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: price,
      mrp: mrp != null && mrp > price ? mrp : null,
      // Some old records hold a server path instead of a URL: skip those.
      imageUrls: images,
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      vendorId: json['shop'] is String
          ? json['shop'] as String
          : (shop['_id'] as String? ?? ''),
      vendorName: shop['name'] as String? ?? '',
      city: address['city'] as String? ?? '',
      specifications: specs,
      listedAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
