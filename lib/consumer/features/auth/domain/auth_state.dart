import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';

/// Where the customer is in the sign-in flow:
/// Send OTP -> Verify OTP -> (new number) Register -> signed in.
class AuthState {
  /// Signed-in customer; null while signed out.
  final CustomerProfile? user;

  /// Number the OTP was sent to (enables the Verify OTP screen).
  final String? otpMobile;

  /// Number verified by OTP but not registered yet (enables Register).
  final String? verifiedMobile;

  const AuthState({this.user, this.otpMobile, this.verifiedMobile});

  bool get isSignedIn => user != null;
}
