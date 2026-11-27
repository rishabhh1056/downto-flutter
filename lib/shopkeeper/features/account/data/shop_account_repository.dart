import 'dart:convert';

import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shopkeeper account source. Today it is stored on the device; with the
/// backend it will come from vendor registration / login APIs.
abstract class ShopAccountRepository {
  /// Synchronous so routing can decide instantly (onboarding vs dashboard).
  ShopAccount? current();
  Future<ShopAccount> register(ShopAccount account);
  Future<ShopAccount> update(ShopAccount account);
  Future<void> signOut();
}

/// MOCK — local implementation, no network call.
class LocalShopAccountRepository implements ShopAccountRepository {
  final SharedPreferences _prefs;

  const LocalShopAccountRepository(this._prefs);

  @override
  ShopAccount? current() {
    final raw = _prefs.getString(PrefKeys.shopAccount);
    if (raw == null) return null;
    try {
      return ShopAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null; // corrupted entry -> treat as not registered
    }
  }

  Future<ShopAccount> _save(ShopAccount account) async {
    await _prefs.setString(PrefKeys.shopAccount, jsonEncode(account.toJson()));
    return account;
  }

  @override
  Future<ShopAccount> register(ShopAccount account) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return _save(account);
  }

  @override
  Future<ShopAccount> update(ShopAccount account) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _save(account);
  }

  @override
  Future<void> signOut() => _prefs.remove(PrefKeys.shopAccount);
}
