import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/domain/auth_state.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() {
    final repo = ref.watch(authRepositoryProvider);
    // The server rejected a token: end that session (the router then sends
    // the user to log in again).
    ref.listen(sessionExpiryProvider, (_, expired) {
      if (expired != null) _onExpired(expired.role);
    });
    return AuthState(user: repo.currentUser(), phone: repo.currentPhone());
  }

  Future<void> _onExpired(String role) async {
    if (role == SessionRole.shopkeeper) {
      await _repo.signOutShopkeeper();
      ref.read(sessionEpochProvider.notifier).bump();
      state = AuthState(user: state.user, phone: state.phone);
      ref.read(sessionResetProvider.notifier).bump();
    } else {
      await signOut();
      ref.read(sessionResetProvider.notifier).bump();
    }
  }

  /// Starts an OTP login for [role] (consumer or shopkeeper) of [mobile].
  Future<void> sendOtp(
    String mobile, {
    String role = SessionRole.consumer,
  }) async {
    await _repo.sendOtp(mobile);
    state = AuthState(
      user: state.user,
      phone: state.phone,
      otpMobile: mobile,
      otpRole: role,
    );
  }

  /// Returns the account that is now signed in for the role being verified,
  /// or null when this number has no account for that role yet (register next).
  Future<CustomerProfile?> verifyOtp(String otp) async {
    final mobile = state.otpMobile;
    final role = state.otpRole;
    if (mobile == null) throw StateError('No OTP was sent');
    final account = await _repo.verifyOtp(mobile, otp, role: role);
    if (account == null) {
      state = AuthState(
        user: state.user,
        phone: state.phone,
        verifiedMobile: mobile,
        verifiedRole: role,
      );
    } else {
      state = AuthState(
        user: account.isShopkeeper ? state.user : account,
        phone: account.mobile,
      );
    }
    ref.read(sessionEpochProvider.notifier).bump();
    return account;
  }

  Future<CustomerProfile> register(CustomerProfile profile) async {
    final account = await _repo.register(profile);
    state = AuthState(
      user: account.isShopkeeper ? state.user : account,
      phone: account.mobile,
    );
    ref.read(sessionEpochProvider.notifier).bump();
    return account;
  }

  /// The shop registration finished: the number is no longer "verified but
  /// unregistered" for the shopkeeper role.
  void shopRegistered() {
    state = AuthState(
      user: state.user,
      phone: state.phone ?? state.verifiedMobile,
    );
    ref.read(sessionEpochProvider.notifier).bump();
  }

  Future<void> updateProfile(CustomerProfile profile) async {
    state = AuthState(
      user: await _repo.updateProfile(profile),
      phone: state.phone,
    );
  }

  /// Ends the shopkeeper session; the consumer session stays.
  Future<void> signOutShopkeeper() async {
    await _repo.signOutShopkeeper();
    state = AuthState(user: state.user, phone: state.phone);
    ref.read(sessionEpochProvider.notifier).bump();
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState();
    ref.read(sessionEpochProvider.notifier).bump();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
