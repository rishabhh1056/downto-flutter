import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences instance, created once in `main()` and injected via
/// `ProviderScope.overrides` so it can be read synchronously everywhere.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesProvider must be overridden in main()',
  );
});

class PrefKeys {
  PrefKeys._();

  static const String wishlist = 'wishlist_product_ids';
  static const String recentSearches = 'recent_searches';
  static const String shopAccount = 'shopkeeper_account';
  static const String customerAccounts = 'customer_accounts';
  static const String customerSession = 'customer_session_mobile';
  static const String authToken = 'auth_token';
}
