import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nukkad_mart/core/utils/image_urls.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_demo_data.dart';

/// The shop's own catalogue. An API implementation will implement this later.
abstract class ShopProductRepository {
  Future<List<ShopProduct>> getProducts();
  Future<ShopProduct> save(ShopProduct product, {String? imagePath});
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
  Future<ShopProduct> save(ShopProduct product, {String? imagePath}) async {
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

/// Real shopkeeper product API implementation.
class ApiShopProductRepository implements ShopProductRepository {
  final Dio _dio;
  final String shopId;

  const ApiShopProductRepository(this._dio, this.shopId);

  @override
  Future<List<ShopProduct>> getProducts() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/shops/$shopId/products',
        queryParameters: const {'page': 1, 'limit': 50},
      );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      final list = data['products'] as List? ?? const [];
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) _fromJson(item),
      ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on DioException catch (e) {
      throw _apiError(e);
    }
  }

  @override
  Future<ShopProduct> save(ShopProduct product, {String? imagePath}) async {
    final specs = jsonEncode([
      for (final spec in product.specifications)
        {'title': spec.label, 'value': spec.value},
    ]);
    final fields = <String, dynamic>{
      'name': product.name,
      'category': product.categoryId,
      'sellingPrice': _number(product.price),
      'description': product.description,
      'specifications': specs,
      'isActive': product.isActive.toString(),
    };
    if (product.subcategoryId != null) {
      fields['subcategory'] = product.subcategoryId;
    }
    if (product.mrp != null) fields['mrp'] = _number(product.mrp!);

    if (imagePath != null) {
      fields['image'] = await MultipartFile.fromFile(
        imagePath,
        filename: imagePath.split(RegExp(r'[\\/]')).last,
      );
    }

    try {
      final isNew = product.id.startsWith('sp_');
      final res = isNew
          ? await _dio.post<Map<String, dynamic>>(
              '/products',
              data: FormData.fromMap(fields),
            )
          : await _dio.put<Map<String, dynamic>>(
              '/products/${product.id}',
              data: FormData.fromMap(fields),
            );
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      final created = data['product'] as Map<String, dynamic>?;
      return created == null ? product : _fromJson(created);
    } on DioException catch (e) {
      throw _apiError(e);
    }
  }

  @override
  Future<void> delete(String id) async {
    // Delete endpoint is not part of the provided API contract.
    throw Exception('Product delete is not available from this API');
  }

  static String _number(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toString();

  static Exception _apiError(DioException e) {
    final data = e.response?.data;
    final message = data is Map ? data['message'] as String? : null;
    if (message != null && message.isNotEmpty) return Exception(message);
    if (e.response != null) {
      return Exception('Server returned ${e.response?.statusCode}');
    }
    return Exception(
      'Could not reach the server. Check your internet and try again.',
    );
  }

  static String? _mapId(Object? value) {
    if (value is Map) return value['_id'] as String?;
    return value is String ? value : null;
  }

  static ShopProduct _fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final subcategory = json['subcategory'];
    final specs = <ShopProductSpec>[];
    for (final item in json['specifications'] as List? ?? const []) {
      if (item is Map) {
        specs.add(
          ShopProductSpec(
            item['title'] as String? ?? '',
            item['value'] as String? ?? '',
          ),
        );
      }
    }
    // One `image` or a list of `images` (server paths are dropped).
    final images = parseImageUrls(json, const ['image', 'images']);
    return ShopProduct(
      id: json['_id'] as String,
      name: json['name'] as String? ?? '',
      categoryId: _mapId(category) ?? '',
      subcategoryId: _mapId(subcategory),
      price: (json['sellingPrice'] as num?)?.toDouble() ?? 0,
      mrp: (json['mrp'] as num?)?.toDouble(),
      description: json['description'] as String? ?? '',
      specifications: specs,
      imageUrls: images,
      isActive: json['isActive'] != false,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
