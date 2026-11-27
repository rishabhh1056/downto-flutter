import 'dart:convert';

import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Thrown when the entered OTP does not match.
class InvalidOtpException implements Exception {
  const InvalidOtpException();

  @override
  String toString() => 'Incorrect OTP. Please try again.';
}

/// Customer authentication (mobile + OTP). An API implementation replaces
/// [MockAuthRepository] once the backend / SMS provider exists.
abstract class AuthRepository {
  /// Signed-in customer, read synchronously so routing can decide instantly.
  CustomerProfile? currentUser();

  Future<void> sendOtp(String mobile);

  /// Verifies [otp] for [mobile]. Returns the existing account, or null when
  /// the number is new and must register. Throws [InvalidOtpException].
  Future<CustomerProfile?> verifyOtp(String mobile, String otp);

  /// Creates the account for a verified number and signs it in.
  Future<CustomerProfile> register(CustomerProfile profile);

  Future<CustomerProfile> updateProfile(CustomerProfile profile);

  Future<void> signOut();
}

/// MOCK — no SMS is sent and nothing leaves the device. Every number gets the
/// fixed [demoOtp]; accounts are stored locally per mobile number so a
/// returning number skips registration.
class MockAuthRepository implements AuthRepository {
  /// Demo-only OTP. Remove together with this class when the real API lands.
  static const String demoOtp = '123456';

  final SharedPreferences _prefs;

  const MockAuthRepository(this._prefs);

  Map<String, dynamic> _accounts() {
    final raw = _prefs.getString(PrefKeys.customerAccounts);
    if (raw == null) return {};
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return {}; // corrupted entry -> no local accounts
    }
  }

  CustomerProfile? _account(String mobile) {
    final json = _accounts()[mobile];
    if (json is! Map<String, dynamic>) return null;
    try {
      return CustomerProfile.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<CustomerProfile> _saveAndSignIn(CustomerProfile profile) async {
    final accounts = _accounts()..[profile.mobile] = profile.toJson();
    await _prefs.setString(PrefKeys.customerAccounts, jsonEncode(accounts));
    await _prefs.setString(PrefKeys.customerSession, profile.mobile);
    return profile;
  }

  @override
  CustomerProfile? currentUser() {
    final mobile = _prefs.getString(PrefKeys.customerSession);
    return mobile == null ? null : _account(mobile);
  }

  @override
  Future<void> sendOtp(String mobile) =>
      Future<void>.delayed(const Duration(milliseconds: 800));

  @override
  Future<CustomerProfile?> verifyOtp(String mobile, String otp) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (otp != demoOtp) throw const InvalidOtpException();
    final existing = _account(mobile);
    if (existing != null)
      await _prefs.setString(PrefKeys.customerSession, mobile);
    return existing;
  }

  @override
  Future<CustomerProfile> register(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return _saveAndSignIn(profile);
  }

  @override
  Future<CustomerProfile> updateProfile(CustomerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return _saveAndSignIn(profile);
  }

  @override
  Future<void> signOut() => _prefs.remove(PrefKeys.customerSession);
}
