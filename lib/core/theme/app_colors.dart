import 'package:flutter/material.dart';

/// Single source of truth for every colour used in the app.
/// Screens must use these tokens (or the ThemeData built from them),
/// never ad-hoc colour literals.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF1F3C88); // deep royal blue
  static const Color primaryDark = Color(0xFF162C66);
  static const Color primarySoft = Color(0xFFEAF0FB); // tinted backgrounds
  static const Color secondary = Color(0xFFF08A24); // saffron accent
  static const Color secondarySoft = Color(0xFFFDF1E4);

  // Surfaces
  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F3F6);

  // Text
  static const Color textPrimary = Color(0xFF151923);
  static const Color textSecondary = Color(0xFF5B6270);
  static const Color textMuted = Color(0xFF9AA1AD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders
  static const Color border = Color(0xFFE6E8EC);
  static const Color borderStrong = Color(0xFFD3D7DE);

  // Feedback
  static const Color success = Color(0xFF1E8E5A);
  static const Color successSoft = Color(0xFFE6F5EE);
  static const Color warning = Color(0xFFC77A0A);
  static const Color warningSoft = Color(0xFFFDF3E1);
  static const Color error = Color(0xFFD14343);
  static const Color errorSoft = Color(0xFFFBEBEB);
  static const Color info = Color(0xFF2F6FDB);
  static const Color infoSoft = Color(0xFFEAF1FD);

  // Warm header gradient (top of dashboards)
  static const Color headerWarm = Color(0xFFFFE9C9);
  static const Color headerWarmSoft = Color(0xFFFFF5E8);

  // Header controls
  static const Color reels = Color(0xFFE23744); // warm red "Reels" pill
  static const Color modeTrack = Color(
    0xFFDCEBFC,
  ); // light cool-blue toggle track
  static const Color modeTrackBorder = Color(0xFFC6DDF8);

  // Misc
  static const Color whatsapp = Color(0xFF1FA855);
  static const Color wishlist = Color(0xFFE5484D);
  static const Color rating = Color(0xFFF5A524);
  static const Color scrim = Color(0x99000000);
}
