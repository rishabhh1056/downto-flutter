import 'package:shared_preferences/shared_preferences.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';

abstract class WishlistRepository {
  Future<WishlistData> getWishlist();
  Future<Set<String>> getIds();
  Future<void> add(String productId, {bool clearPrevious = false});
  Future<void> remove(String productId);
  Future<void> clearWishlist();
  Future<void> sendInquiryFromWishlist({
    required String name,
    required String phone,
    required String city,
    required String message,
    List<String>? productIds,
  });
}

class LocalWishlistRepository implements WishlistRepository {
  final SharedPreferences _prefs;

  const LocalWishlistRepository(this._prefs);

  Set<String> _read() =>
      (_prefs.getStringList(PrefKeys.wishlist) ?? const []).toSet();

  Future<void> _write(Set<String> ids) =>
      _prefs.setStringList(PrefKeys.wishlist, ids.toList());

  @override
  Future<WishlistData> getWishlist() async {
    return const WishlistData();
  }

  @override
  Future<Set<String>> getIds() async => _read();

  @override
  Future<void> add(String productId, {bool clearPrevious = false}) =>
      _write(_read()..add(productId));

  @override
  Future<void> remove(String productId) => _write(_read()..remove(productId));

  @override
  Future<void> clearWishlist() => _write(<String>{});

  @override
  Future<void> sendInquiryFromWishlist({
    required String name,
    required String phone,
    required String city,
    required String message,
    List<String>? productIds,
  }) async {}
}
