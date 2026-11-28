import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/categories/data/api_category_repository.dart';
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/catalog/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ApiCategoryRepository(dio, ShopApi(dio));
});

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).getCategories(),
);

final categoryByIdProvider = FutureProvider.family<Category?, String>(
  (ref, id) => ref.watch(categoryRepositoryProvider).getCategoryById(id),
);
