import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_api.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';

/// Categories with subcategories from the API, for every dropdown / chip
/// list that lets a user pick one (shop registration, product form...).
/// Reloaded after login / logout.
final catalogProvider = FutureProvider<List<Category>>((ref) {
  ref.watch(sessionEpochProvider);
  return CategoryApi(ref.watch(dioProvider)).fetchTree();
});

/// Finds a shop's category in [all]: by id, else by name (accounts created
/// before categories came from the API only know the name).
Category? findShopCategory(List<Category> all, {String? id, String? name}) {
  for (final c in all) {
    if (id != null && id.isNotEmpty && c.id == id) return c;
  }
  final wanted = name?.trim().toLowerCase();
  if (wanted == null || wanted.isEmpty) return null;
  for (final c in all) {
    if (c.name.trim().toLowerCase() == wanted) return c;
  }
  return null;
}
