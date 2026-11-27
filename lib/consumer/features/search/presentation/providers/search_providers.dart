import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product_filter.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/search/data/search_repository.dart';

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => LocalSearchRepository(
    ref.watch(productRepositoryProvider),
    ref.watch(vendorRepositoryProvider),
  ),
);

/// Results for a submitted query (+ product filters / sort).
final searchResultsProvider =
    FutureProvider.family<SearchResults, ProductFilter>(
      (ref, filter) => ref.watch(searchRepositoryProvider).search(filter),
    );

final searchSuggestionsProvider = FutureProvider.family<List<String>, String>(
  (ref, query) => ref.watch(searchRepositoryProvider).suggestions(query),
);

final recentSearchStoreProvider = Provider<RecentSearchStore>(
  (ref) => RecentSearchStore(ref.watch(sharedPreferencesProvider)),
);

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(recentSearchStoreProvider).read();

  Future<void> add(String term) async {
    state = await ref.read(recentSearchStoreProvider).add(term);
  }

  Future<void> clear() async {
    await ref.read(recentSearchStoreProvider).clear();
    state = const [];
  }
}

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
      RecentSearchesNotifier.new,
    );
