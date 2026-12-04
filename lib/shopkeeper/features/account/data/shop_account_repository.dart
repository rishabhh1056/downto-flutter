import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shopkeeper account source. Today it is stored on the device; with the
/// backend it will come from vendor registration / login APIs.
abstract class ShopAccountRepository {
  /// Synchronous so routing can decide instantly (onboarding vs dashboard).
  ShopAccount? current();
  Future<ShopAccount> register(
    ShopAccount account, {
    String? aadharCardPath,
    String? panCardPath,
    String? logoPath,
    List<String> bannerPaths = const [],
  });

  /// Saves the editable shop details (everything except the mobile number and
  /// the Aadhaar / PAN documents). [logoPath] uploads a new logo.
  Future<ShopAccount> update(
    ShopAccount account, {
    String? logoPath,
    List<String> bannerPaths = const [],
    List<String> removeBannerUrls = const [],
  });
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
  Future<ShopAccount> register(
    ShopAccount account, {
    String? aadharCardPath,
    String? panCardPath,
    String? logoPath,
    List<String> bannerPaths = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1000));
    return _save(account);
  }

  @override
  Future<ShopAccount> update(
    ShopAccount account, {
    String? logoPath,
    List<String> bannerPaths = const [],
    List<String> removeBannerUrls = const [],
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _save(
      account.copyWith(
        bannerUrls: [
          for (final u in account.bannerUrls)
            if (!removeBannerUrls.contains(u)) u,
        ],
      ),
    );
  }

  @override
  Future<void> signOut() => _prefs.remove(PrefKeys.shopAccount);
}

class ApiShopAccountRepository implements ShopAccountRepository {
  final Dio _dio;
  final SharedPreferences _prefs;

  const ApiShopAccountRepository(this._dio, this._prefs);

  /// The shop of the signed-in shopkeeper: the locally saved copy (after a
  /// registration / edit), else the one the server sent at login
  /// (`/auth/me`, stored by the auth layer).
  @override
  ShopAccount? current() {
    final raw = _prefs.getString(PrefKeys.shopAccount);
    if (raw != null) {
      try {
        return ShopAccount.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // corrupted entry -> fall back to the server copy
      }
    }
    final me = _prefs.getString(PrefKeys.shopkeeperMe);
    if (me == null) return null;
    try {
      return ShopAccount.fromMe(jsonDecode(me) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<ShopAccount> _save(ShopAccount account) async {
    await _prefs.setString(PrefKeys.shopAccount, jsonEncode(account.toJson()));
    return account;
  }

  @override
  Future<ShopAccount> register(
    ShopAccount account, {
    String? aadharCardPath,
    String? panCardPath,
    String? logoPath,
    List<String> bannerPaths = const [],
  }) async {
    if (aadharCardPath == null || panCardPath == null) {
      throw Exception('Aadhaar card and PAN card are required');
    }

    final fields = <String, dynamic>{
      'ownerName': account.ownerName,
      'mobile': account.mobile,
      'shopName': account.shopName,
      'shopCategory': account.categoryName,
      'aboutShop': account.description,
      'shopAddress': account.area,
      'city': account.city,
      'state': account.state,
      'pincode': account.pincode,
      'gstNumber': account.gstNumber,
      if (account.email.trim().isNotEmpty) 'email': account.email.trim(),
      if (account.openHours.trim().isNotEmpty)
        'openingHours': account.openHours.trim(),
      if (account.whatsapp.trim().isNotEmpty)
        'whatsAppNumber': account.whatsapp.trim(),
      // Shop position (customers get directions to it).
      if (account.latitude != null) 'latitude': account.latitude.toString(),
      if (account.longitude != null) 'longitude': account.longitude.toString(),
      // Optional identity numbers (either one, or none).
      if (account.panNumber.isNotEmpty) 'panNumber': account.panNumber,
      if (account.epicNumber.isNotEmpty) 'epicNumber': account.epicNumber,
      // Shop theme colour (`#RRGGBB`) and optional logo.
      'color': ShopTheme.normalize(account.colorHex) ?? ShopTheme.defaultHex,
      if (logoPath != null) 'image': await _file(logoPath),
      // Shop banner (shown on the shop page) and social links.
      if (account.website.trim().isNotEmpty)
        'website': _website(account.website),
      if (account.instagram.trim().isNotEmpty)
        'instagram': _instagram(account.instagram),
      'aadharCard': await MultipartFile.fromFile(
        aadharCardPath,
        filename: aadharCardPath.split(RegExp(r'[\\/]')).last,
      ),
      'panCard': await MultipartFile.fromFile(
        panCardPath,
        filename: panCardPath.split(RegExp(r'[\\/]')).last,
      ),
    };

    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/auth/register-shopkeeper',
        data: await _form(fields, bannerPaths),
      );
      if (res.data?['success'] == false) {
        throw Exception(res.data?['message'] ?? 'Shop registration failed');
      }
      final data = res.data?['data'] as Map<String, dynamic>? ?? const {};
      final shop = data['shop'] as Map<String, dynamic>?;
      final id = shop?['_id'] as String? ?? account.id;
      // If the server logs the new shopkeeper in, keep that session.
      final token = data['token'];
      if (token is String && token.isNotEmpty) {
        await _prefs.setString(PrefKeys.shopkeeperToken, token);
      }
      // Keep what the server stored (logo URL, colour) when it sends it back.
      final image = shop?['image']?.toString() ?? '';
      final color = ShopTheme.normalize(shop?['color']?.toString());
      return _save(
        account.copyWith(
          id: id,
          status: ShopStatus.underReview,
          logoUrl: image.startsWith('http') ? image : null,
          colorHex: color,
        ),
      );
    } on DioException catch (e) {
      throw Exception(
        _message(e) ?? 'Could not register shop. Please try again.',
      );
    }
  }

  static String? _message(DioException e) {
    final data = e.response?.data;
    if (data is! Map) return null;
    final message = data['message'];
    if (message is! String || message.isEmpty) return null;
    final errors = data['errors'];
    if (errors is List && errors.isNotEmpty && errors.first is Map) {
      final detail = (errors.first as Map)['message'];
      if (detail is String && detail.isNotEmpty) return '$message: $detail';
    }
    return message;
  }

  /// `https://` is added when missing; empty stays empty.
  static String _website(String v) {
    final s = v.trim();
    if (s.isEmpty) return '';
    return s.startsWith('http') ? s : 'https://$s';
  }

  /// A bare @handle becomes its instagram.com link (the API stores links).
  static String _instagram(String v) {
    final s = v.trim();
    if (s.isEmpty) return '';
    if (s.contains('/') || s.contains('.')) {
      return s.startsWith('http') ? s : 'https://$s';
    }
    return 'https://instagram.com/${s.replaceFirst('@', '')}';
  }

  /// Multipart body; every banner is sent as its own `detailimage` part (the
  /// same field name repeated, which is how several files are uploaded).
  static Future<FormData> _form(
    Map<String, dynamic> fields,
    List<String> bannerPaths,
  ) async {
    final form = FormData.fromMap(fields);
    // Never more than the backend accepts per request (see kMaxShopBanners).
    for (final p in bannerPaths.take(kMaxShopBanners)) {
      form.files.add(MapEntry('detailimage', await _file(p)));
    }
    return form;
  }

  static Future<MultipartFile> _file(String path) =>
      MultipartFile.fromFile(path, filename: path.split(RegExp(r'[\\/]')).last);

  /// `PUT /shops/:id` (multipart) with the shopkeeper token. Everything that
  /// can be edited is sent EXCEPT the mobile number and the Aadhaar / PAN
  /// documents, and only fields that actually changed. Then `/auth/me` is
  /// re-read so the app shows exactly what the server saved (e.g. the new
  /// logo URL).
  @override
  Future<ShopAccount> update(
    ShopAccount account, {
    String? logoPath,
    List<String> bannerPaths = const [],
    List<String> removeBannerUrls = const [],
  }) async {
    final id = account.id;
    if (id.isEmpty || id.startsWith('shop_')) {
      throw Exception(
        'Your shop is not linked to the server yet. Please log in again.',
      );
    }
    final old = current();
    final fields = <String, dynamic>{};
    void put(String key, String value, String? before) {
      if (before == null || value != before) fields[key] = value;
    }

    put('ownerName', account.ownerName, old?.ownerName);
    put('shopName', account.shopName, old?.shopName);
    put('shopCategory', account.categoryName, old?.categoryName);
    put('aboutShop', account.description, old?.description);
    put('shopAddress', account.area, old?.area);
    put('city', account.city, old?.city);
    put('state', account.state, old?.state);
    put('pincode', account.pincode, old?.pincode);
    put('email', account.email, old?.email);
    put('whatsAppNumber', account.whatsapp, old?.whatsapp);
    put('openingHours', account.openHours, old?.openHours);
    if (account.latitude != null && account.longitude != null) {
      put('latitude', account.latitude.toString(), old?.latitude?.toString());
      put(
        'longitude',
        account.longitude.toString(),
        old?.longitude?.toString(),
      );
    }
    put(
      'color',
      ShopTheme.normalize(account.colorHex) ?? ShopTheme.defaultHex,
      ShopTheme.normalize(old?.colorHex),
    );
    put('website', _website(account.website), _website(old?.website ?? ''));
    put(
      'instagram',
      _instagram(account.instagram),
      _instagram(old?.instagram ?? ''),
    );
    if (logoPath != null) fields['image'] = await _file(logoPath);
    // Banners (checked on the live API, 2026-12-04): new `detailimage` files
    // are ADDED to the shop's banners, and `removeDetailImages` (JSON list of
    // URLs) deletes those banners. Both work in the same request.
    if (removeBannerUrls.isNotEmpty) {
      fields['removeDetailImages'] = jsonEncode(removeBannerUrls);
    }
    if (fields.isEmpty && bannerPaths.isEmpty) return account;

    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/shops/$id',
        data: await _form(fields, bannerPaths),
      );
      if (res.data?['success'] == false) {
        throw Exception(res.data?['message'] ?? 'Could not update the shop');
      }
      await _refreshFromServer();
      return current() ?? await _save(account);
    } on DioException catch (e) {
      throw Exception(
        _message(e) ?? 'Could not update the shop. Please try again.',
      );
    }
  }

  /// Re-reads `/auth/me` and makes it the source of the shop account.
  Future<void> _refreshFromServer() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/auth/me');
      final data = res.data?['data'];
      if (data is Map) {
        await _prefs.setString(PrefKeys.shopkeeperMe, jsonEncode(data));
        await _prefs.remove(PrefKeys.shopAccount);
      }
    } catch (_) {
      // Keep the old copy; the next login refreshes it.
    }
  }

  /// Ends the SHOPKEEPER session only; the consumer session of the same
  /// number stays signed in.
  @override
  Future<void> signOut() async {
    await _prefs.remove(PrefKeys.shopAccount);
    await _prefs.remove(PrefKeys.shopkeeperMe);
    await _prefs.remove(PrefKeys.shopkeeperToken);
    await _prefs.remove(PrefKeys.activeRole);
  }
}
