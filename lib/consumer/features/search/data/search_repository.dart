import 'package:shared_preferences/shared_preferences.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';

class SearchResults {
  final List<Product> products;
  final List<Vendor> vendors;

  const SearchResults({this.products = const [], this.vendors = const []});

  bool get isEmpty => products.isEmpty && vendors.isEmpty;
}

/// Search is isolated behind this interface so a backend search endpoint
/// can replace the local implementation without touching the UI.
abstract class SearchRepository {
  Future<SearchResults> search(ProductFilter filter);
  Future<List<String>> suggestions(String query);
  List<String> popularSearches();
}

class LocalSearchRepository implements SearchRepository {
  final ProductRepository _products;
  final VendorRepository _vendors;

  const LocalSearchRepository(this._products, this._vendors);

  @override
  Future<SearchResults> search(ProductFilter filter) async {
    if (filter.query.trim().isEmpty) return const SearchResults();
    final results = await Future.wait([
      _products.getProducts(filter),
      _vendors.searchVendors(filter.query),
    ]);
    return SearchResults(
      products: results[0] as List<Product>,
      vendors: results[1] as List<Vendor>,
    );
  }

  @override
  Future<List<String>> suggestions(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final products = await _products.getProducts(const ProductFilter());
    final vendors = await _vendors.getVendors();
    final names = <String>{
      ...products.map((p) => p.name),
      ...vendors.map((v) => v.shopName),
      ...popularSearches(),
    };
    return names.where((n) => n.toLowerCase().contains(q)).take(8).toList();
  }

  @override
  List<String> popularSearches() => const [
    'Smartphone',
    'Saree',
    'Sofa',
    'Sneakers',
    'Basmati rice',
    'Drill',
    'Headphones',
    'Engine oil',
  ];
}

/// Recent search terms kept on the device.
class RecentSearchStore {
  final SharedPreferences _prefs;
  static const _max = 8;

  const RecentSearchStore(this._prefs);

  List<String> read() =>
      _prefs.getStringList(PrefKeys.recentSearches) ?? const [];

  Future<List<String>> add(String term) async {
    final t = term.trim();
    if (t.isEmpty) return read();
    final updated = [
      t,
      ...read().where((e) => e.toLowerCase() != t.toLowerCase()),
    ].take(_max).toList();
    await _prefs.setStringList(PrefKeys.recentSearches, updated);
    return updated;
  }

  Future<void> clear() => _prefs.remove(PrefKeys.recentSearches);
}
