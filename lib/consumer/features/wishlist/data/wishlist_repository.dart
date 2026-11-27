import 'package:shared_preferences/shared_preferences.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

/// Stores wishlisted product IDs. The local implementation persists on the
/// device; a remote implementation can sync with the backend later.
abstract class WishlistRepository {
  Future<Set<String>> getIds();
  Future<void> add(String productId);
  Future<void> remove(String productId);
}

class LocalWishlistRepository implements WishlistRepository {
  final SharedPreferences _prefs;

  const LocalWishlistRepository(this._prefs);

  Set<String> _read() =>
      (_prefs.getStringList(PrefKeys.wishlist) ?? const []).toSet();

  Future<void> _write(Set<String> ids) =>
      _prefs.setStringList(PrefKeys.wishlist, ids.toList());

  @override
  Future<Set<String>> getIds() async => _read();

  @override
  Future<void> add(String productId) => _write(_read()..add(productId));

  @override
  Future<void> remove(String productId) => _write(_read()..remove(productId));
}
