import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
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

/// Authentication (mobile + OTP) for both consumers and shopkeepers.
abstract class AuthRepository {
  /// Signed-in user, read synchronously so routing can decide instantly.
  CustomerProfile? currentUser();

  Future<void> sendOtp(String mobile);

  /// Verifies [otp] for [mobile]. Returns the existing account (now signed
  /// in), or null when the number is new and must register.
  /// Throws [InvalidOtpException].
  Future<CustomerProfile?> verifyOtp(String mobile, String otp);

  /// Creates the account (role taken from [profile]) for a verified number and
  /// signs it in.
  Future<CustomerProfile> register(CustomerProfile profile);

  Future<CustomerProfile> updateProfile(CustomerProfile profile);

  Future<void> signOut();
}

/// Local session: accounts by mobile number + the signed-in number + token.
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

  CustomerProfile? account(String mobile) {
    final json = _accounts()[mobile];
    if (json is! Map<String, dynamic>) return null;
    try {
      return CustomerProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  CustomerProfile? current() {
    final mobile = _prefs.getString(PrefKeys.customerSession);
    return mobile == null ? null : account(mobile);
  }

  String? get token => _prefs.getString(PrefKeys.authToken);

  Future<CustomerProfile> save(CustomerProfile profile, {String? token}) async {
    final accounts = _accounts()..[profile.mobile] = profile.toJson();
    await _prefs.setString(PrefKeys.customerAccounts, jsonEncode(accounts));
    await _prefs.setString(PrefKeys.customerSession, profile.mobile);
    if (token != null) await _prefs.setString(PrefKeys.authToken, token);
    return profile;
  }

  Future<void> clear() async {
    await _prefs.remove(PrefKeys.customerSession);
    await _prefs.remove(PrefKeys.authToken);
  }
}

/// Real backend: `POST /auth/send-otp`, `/auth/verify-otp`, `/auth/register`.
///
/// verify-otp returns `{token, user}` for an existing number (logged in), and
/// for a new number only a short-lived token that must be sent as the Bearer
/// token to register.
class ApiAuthRepository implements AuthRepository {
  final Dio _dio;
  final AuthSessionStore _store;

  /// Short-lived token from verify-otp for a number that is not registered.
  String? _registerToken;

  ApiAuthRepository(this._dio, SharedPreferences prefs)
    : _store = AuthSessionStore(prefs);

  @override
  CustomerProfile? currentUser() => _store.current();

  /// Runs [call] and converts transport/server failures to [AuthException]
  /// (or [InvalidOtpException] when [otpStep] is true).
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body, {
    String? bearer,
    bool otpStep = false,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: bearer == null
            ? null
            : Options(headers: {'Authorization': 'Bearer $bearer'}),
      );
      final json = res.data ?? const <String, dynamic>{};
      if (json['success'] == false) {
        throw _failure(json['message'] as String?, otpStep);
      }
      return json;
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map ? data['message'] as String? : null;
      if (e.response != null) throw _failure(message, otpStep);
      throw const AuthException(
        'Could not reach the server. Check your internet and try again.',
      );
    }
  }

  AuthException _failure(String? message, bool otpStep) {
    final text = (message == null || message.isEmpty)
        ? 'Something went wrong. Please try again.'
        : message;
    return otpStep ? InvalidOtpException(text) : AuthException(text);
  }

  @override
  Future<void> sendOtp(String mobile) async {
    await _post('/auth/send-otp', {'phone': mobile});
  }

  @override
  Future<CustomerProfile?> verifyOtp(String mobile, String otp) async {
    final json = await _post('/auth/verify-otp', {
      'phone': mobile,
      'otp': otp,
    }, otpStep: true);
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final token = data['token'] as String?;
    final user = data['user'];
    if (user is Map<String, dynamic>) {
      _registerToken = null;
      return _store.save(CustomerProfile.fromApi(user), token: token);
    }
    // New number: keep the register token for the next step.
    _registerToken = token;
    return null;
  }

  @override
  Future<CustomerProfile> register(CustomerProfile profile) async {
    final token = _registerToken;
    if (token == null) {
      throw const AuthException('Session expired. Please verify OTP again.');
    }
    final json = await _post('/auth/register', {
      'role': profile.role,
      'name': profile.name,
      'phone': profile.mobile,
      'city': profile.city,
      'pincode': profile.pincode,
      if (profile.email.isNotEmpty) 'email': profile.email,
    }, bearer: token);
    final data = (json['data'] as Map<String, dynamic>?) ?? const {};
    final user = data['user'];
    _registerToken = null;
    final saved = user is Map<String, dynamic>
        ? CustomerProfile.fromApi(user)
        : profile;
    return _store.save(saved, token: data['token'] as String?);
  }

  /// No update-profile API yet: the change is kept on this device only.
  @override
  Future<CustomerProfile> updateProfile(CustomerProfile profile) =>
      _store.save(profile);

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
  Future<void> sendOtp(String mobile) =>
      Future<void>.delayed(const Duration(milliseconds: 800));

  @override
  Future<CustomerProfile?> verifyOtp(String mobile, String otp) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (otp != demoOtp) throw const InvalidOtpException();
    final existing = _store.account(mobile);
    if (existing != null) await _store.save(existing);
    return existing;
  }

  @override
  Future<CustomerProfile> register(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return _store.save(profile);
  }

  @override
  Future<CustomerProfile> updateProfile(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _store.save(profile);
  }

  @override
  Future<void> signOut() => _store.clear();
}
