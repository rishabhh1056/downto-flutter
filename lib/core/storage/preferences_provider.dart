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

  /// Consumer token (kept under the old key so existing sessions survive).
  static const String authToken = 'auth_token';
  static const String shopkeeperToken = 'auth_token_shopkeeper';

  /// Role whose token the HTTP client sends: 'consumer' or 'shopkeeper'.
  static const String activeRole = 'active_role';

  /// Raw `/auth/me` data of the shopkeeper session (user + shop), so the shop
  /// account can be built without a second login.
  static const String shopkeeperMe = 'shopkeeper_me';
}
