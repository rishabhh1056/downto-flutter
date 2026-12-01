import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/products/data/api_product_repository.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiProductRepository(dio, ShopApi(dio));
});

/// Product list for a given filter (category, vendor, search text, sort...).
final productsProvider = FutureProvider.family<List<Product>, ProductFilter>(
  (ref, filter) => ref.watch(productRepositoryProvider).getProducts(filter),
);

final productByIdProvider = FutureProvider.family<Product?, String>(
  (ref, id) => ref.watch(productRepositoryProvider).getProductById(id),
);

final similarProductsProvider = FutureProvider.family<List<Product>, String>((
  ref,
  productId,
) async {
  final product = await ref.watch(productByIdProvider(productId).future);
  if (product == null) return const [];
  return ref.watch(productRepositoryProvider).getSimilar(product);
});
