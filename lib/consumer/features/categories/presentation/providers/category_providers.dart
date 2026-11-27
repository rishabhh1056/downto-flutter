import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/categories/data/category_repository.dart';
import 'package:nukkad_mart/core/catalog/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => const MockCategoryRepository(),
);

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).getCategories(),
);

final categoryByIdProvider = FutureProvider.family<Category?, String>(
  (ref, id) => ref.watch(categoryRepositoryProvider).getCategoryById(id),
);
