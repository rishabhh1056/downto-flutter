import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';

/// Where the user is in the sign-in flow:
/// Send OTP -> Verify OTP -> (new number / role) Register -> signed in.
///
/// One number can be a consumer and a shopkeeper; [otpRole] / [verifiedRole]
/// say which of the two the current OTP flow is about.
class AuthState {
  /// Consumer account of the signed-in number; null while signed out or when
  /// the number only has a shopkeeper session so far.
  final CustomerProfile? user;

  /// Signed-in number (any role).
  final String? phone;

  /// Number the OTP was sent to (enables the Verify OTP screen) and the role
  /// it is being verified for.
  final String? otpMobile;
  final String otpRole;

  /// Number verified by OTP but without an account for [verifiedRole] yet
  /// (enables Register / shop registration).
  final String? verifiedMobile;
  final String? verifiedRole;

  const AuthState({
    this.user,
    this.phone,
    this.otpMobile,
    this.otpRole = 'consumer',
    this.verifiedMobile,
    this.verifiedRole,
  });

  bool get hasConsumer => user != null;
}
