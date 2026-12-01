import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Error shown to the user as-is (message comes from the server or is a
/// friendly network message).
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Thrown when the entered OTP is wrong / expired.
class InvalidOtpException extends AuthException {
  const InvalidOtpException([
    super.message = 'Incorrect OTP. Please try again.',
  ]);
}

/// Authentication (mobile + OTP). One phone number can hold two accounts: a
/// consumer and a shopkeeper. Every login verifies an OTP for ONE role and
/// yields that role's token; the other role needs its own OTP (the backend has
/// no "switch role" call yet).
abstract class AuthRepository {
  /// Consumer account of the signed-in number (read synchronously so routing
  /// can decide instantly). Null when the number has no consumer session.
  CustomerProfile? currentUser();

  /// Signed-in phone number (any role), null when signed out.
  String? currentPhone();

  Future<void> sendOtp(String mobile);

  /// Verifies [otp] for [mobile] as [role]. Returns the account that is now
  /// signed in, or null when the number has no [role] account yet and must
  /// register. Throws [InvalidOtpException].
  Future<CustomerProfile?> verifyOtp(
    String mobile,
    String otp, {
    String role = SessionRole.consumer,
  });

  /// Creates the account (role taken from [profile]) for a verified number and
  /// signs it in.
  Future<CustomerProfile> register(CustomerProfile profile);

  Future<CustomerProfile> updateProfile(CustomerProfile profile);

  /// Ends the shopkeeper session only (consumer stays signed in).
  Future<void> signOutShopkeeper();

  /// Ends every session of this device.
  Future<void> signOut();
}

/// Local sessions: accounts by number + role, one token per role.
class AuthSessionStore {
  final SharedPreferences _prefs;

  const AuthSessionStore(this._prefs);

  Map<String, dynamic> _accounts() {
    final raw = _prefs.getString(PrefKeys.customerAccounts);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {}; // corrupted entry -> no local accounts
    }
  }

  /// Consumer accounts keep the plain number as key (older installs).
  static String _key(String mobile, String role) =>
      role == SessionRole.consumer ? mobile : '$mobile:$role';

  static String _tokenKey(String role) => role == SessionRole.shopkeeper
      ? PrefKeys.shopkeeperToken
      : PrefKeys.authToken;

  CustomerProfile? account(
    String mobile, {
    String role = SessionRole.consumer,
  }) {
    final json = _accounts()[_key(mobile, role)];
    if (json is! Map<String, dynamic>) return null;
    try {
      return CustomerProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  String? get phone => _prefs.getString(PrefKeys.customerSession);

  /// Consumer profile of the signed-in number.
  CustomerProfile? current() {
    final mobile = phone;
    return mobile == null ? null : account(mobile);
  }

  /// Remembers the OTP-verified number (the shop registration pre-fills it).
  Future<void> rememberPhone(String mobile) =>
      _prefs.setString(PrefKeys.customerSession, mobile);

  bool hasToken(String role) => _prefs.getString(_tokenKey(role)) != null;

  /// Saves [profile] (its role decides which account/token) and marks its
  /// number as signed in.
  Future<CustomerProfile> save(CustomerProfile profile, {String? token}) async {
    final accounts = _accounts()
      ..[_key(profile.mobile, profile.role)] = profile.toJson();
    await _prefs.setString(PrefKeys.customerAccounts, jsonEncode(accounts));
    await _prefs.setString(PrefKeys.customerSession, profile.mobile);
    if (token != null) await _prefs.setString(_tokenKey(profile.role), token);
    return profile;
  }

  Future<void> clearShopkeeper() async {
    await _prefs.remove(PrefKeys.shopkeeperToken);
    await _prefs.remove(PrefKeys.shopkeeperMe);
    await _prefs.remove(PrefKeys.shopAccount);
    await _prefs.remove(PrefKeys.activeRole);
  }

  Future<void> clear() async {
    await clearShopkeeper();
    await _prefs.remove(PrefKeys.customerSession);
    await _prefs.remove(PrefKeys.authToken);
  }
}

/// Real backend:
///  - `POST /auth/send-otp`      `{phone}`
///  - `POST /auth/verify-otp`    `{phone, otp, role}` (role: consumer|shopkeeper)
///  - `POST /auth/register`      Bearer = register token from verify-otp
///  - `GET  /auth/me`            user (+ shop for a shopkeeper)
///
/// verify-otp returns `{token, user}` for an existing account, and for a new
/// one only a short-lived token that must be sent as the Bearer token to
/// register.
class ApiAuthRepository implements AuthRepository {
  final Dio _dio;
  final AuthSessionStore _store;
  final SharedPreferences _prefs;

  /// Short-lived token from verify-otp for a number that is not registered.
  String? _registerToken;

  ApiAuthRepository(this._dio, SharedPreferences prefs)
    : _prefs = prefs,
      _store = AuthSessionStore(prefs);

  @override
  CustomerProfile? currentUser() => _store.current();

  @override
  String? currentPhone() => _store.phone;

  Future<Map<String, dynamic>> _call(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? bearer,
    bool otpStep = false,
  }) async {
    try {
      final res = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: bearer == null ? null : {'Authorization': 'Bearer $bearer'},
        ),
      );
      final json = res.data ?? const <String, dynamic>{};
      if (json['success'] == false) {
        final message = json['message'] as String?;
        throw _failure(
          ApiException(
            message == null || message.isEmpty
                ? 'Something went wrong. Please try again.'
                : message,
            statusCode: 400,
          ),
          otpStep,
        );
      }
      return json;
    } on DioException catch (e) {
      throw _failure(apiError(e), otpStep);
    }
  }

  /// During the OTP step a 4xx (except 401) means the code was rejected.
  AuthException _failure(ApiException e, bool otpStep) =>
      otpStep && (e.statusCode ?? 400) < 500 && e.statusCode != 401
      ? InvalidOtpException(e.message)
      : AuthException(e.message);

  @override
  Future<void> sendOtp(String mobile) async {
    await _call('POST', '/auth/send-otp', body: {'phone': mobile});
  }

  @override
  Future<CustomerProfile?> verifyOtp(
    String mobile,
    String otp, {
    String role = SessionRole.consumer,
  }) async {
    final Map<String, dynamic> json;
    try {
      json = await _call(
        'POST',
        '/auth/verify-otp',
        body: {'phone': mobile, 'otp': otp, 'role': role},
        otpStep: true,
      );
    } on AuthException catch (e) {
      // The OTP was fine but this number has no account for the role yet
      // ("No shopkeeper account found for this phone number"): that is not
      // an error, the user registers next.
      if (_isAccountNotFound(e.message)) {
        _registerToken = null;
        await _store.rememberPhone(mobile);
        return null;
      }
      rethrow;
    }
    await _store.rememberPhone(mobile);
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    final token = data['token'] as String?;
    final user = data['user'];
    if (user is Map && token != null) {
      _registerToken = null;
      final profile = CustomerProfile.fromApi(Map<String, dynamic>.from(user));
      await _store.save(profile, token: token);
      if (profile.isShopkeeper) await _syncShopkeeper(token);
      return profile;
    }
    // New number / role: keep the register token for the next step.
    _registerToken = token;
    return null;
  }

  static bool _isAccountNotFound(String message) =>
      RegExp(r'no \w+ account found', caseSensitive: false).hasMatch(message);

  /// Stores `/auth/me` (user + shop) so the shop account is known at once.
  /// Best effort: a failure here must not undo a successful login.
  Future<void> _syncShopkeeper(String token) async {
    try {
      final json = await _call('GET', '/auth/me', bearer: token);
      final data = json['data'];
      if (data is Map) {
        await _prefs.setString(PrefKeys.shopkeeperMe, jsonEncode(data));
        // The server's shop replaces any older local copy.
        await _prefs.remove(PrefKeys.shopAccount);
      }
    } catch (_) {}
  }

  @override
  Future<CustomerProfile> register(CustomerProfile profile) async {
    final token = _registerToken;
    // No register token when verify-otp answered "account not found": send
    // the request anyway and let the server decide (its message is shown).
    final json = await _call(
      'POST',
      '/auth/register',
      body: {
        'role': profile.role,
        'name': profile.name,
        'phone': profile.mobile,
        'city': profile.city,
        'pincode': profile.pincode,
        if (profile.email.isNotEmpty) 'email': profile.email,
      },
      bearer: token,
    );
    final data = (json['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    final user = data['user'];
    _registerToken = null;
    final saved = user is Map
        ? CustomerProfile.fromApi(Map<String, dynamic>.from(user))
        : profile;
    return _store.save(saved, token: data['token'] as String?);
  }

  /// No update-profile API yet: the change is kept on this device only.
  @override
  Future<CustomerProfile> updateProfile(CustomerProfile profile) =>
      _store.save(profile);

  @override
  Future<void> signOutShopkeeper() => _store.clearShopkeeper();

  @override
  Future<void> signOut() => _store.clear();
}

/// MOCK — no SMS is sent and nothing leaves the device. Every number gets the
/// fixed [demoOtp]. Used by tests / offline demos only.
class MockAuthRepository implements AuthRepository {
  static const String demoOtp = '123456';

  final AuthSessionStore _store;

  MockAuthRepository(SharedPreferences prefs)
    : _store = AuthSessionStore(prefs);

  @override
  CustomerProfile? currentUser() => _store.current();

  @override
  String? currentPhone() => _store.phone;

  @override
  Future<void> sendOtp(String mobile) =>
      Future<void>.delayed(const Duration(milliseconds: 800));

  @override
  Future<CustomerProfile?> verifyOtp(
    String mobile,
    String otp, {
    String role = SessionRole.consumer,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (otp != demoOtp) throw const InvalidOtpException();
    await _store.rememberPhone(mobile);
    final existing = _store.account(mobile, role: role);
    if (existing != null) await _store.save(existing, token: 'mock-$role');
    return existing;
  }

  @override
  Future<CustomerProfile> register(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return _store.save(profile, token: 'mock-${profile.role}');
  }

  @override
  Future<CustomerProfile> updateProfile(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _store.save(profile);
  }

  @override
  Future<void> signOutShopkeeper() => _store.clearShopkeeper();

  @override
  Future<void> signOut() => _store.clear();
}
