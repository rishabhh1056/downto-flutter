import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/domain/auth_state.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => MockAuthRepository(ref.watch(sharedPreferencesProvider)),
);

class AuthNotifier extends Notifier<AuthState> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  AuthState build() =>
      AuthState(user: ref.watch(authRepositoryProvider).currentUser());

  Future<void> sendOtp(String mobile) async {
    await _repo.sendOtp(mobile);
    state = AuthState(otpMobile: mobile);
  }

  /// Returns true when the number already has an account (now signed in),
  /// false when it must register next.
  Future<bool> verifyOtp(String otp) async {
    final mobile = state.otpMobile;
    if (mobile == null) throw StateError('No OTP was sent');
    final existing = await _repo.verifyOtp(mobile, otp);
    state = existing != null
        ? AuthState(user: existing)
        : AuthState(verifiedMobile: mobile);
    return existing != null;
  }

  Future<void> register(CustomerProfile profile) async {
    state = AuthState(user: await _repo.register(profile));
  }

  Future<void> updateProfile(CustomerProfile profile) async {
    state = AuthState(user: await _repo.updateProfile(profile));
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
