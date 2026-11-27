import 'package:flutter/material.dart';

/// Nukkad Mart wordmark (transparent PNG, sits on any light background).
/// Size it by [height]; the width follows the logo's aspect ratio.
class AppLogo extends StatelessWidget {
  static const String asset = 'assets/brand/nukkad_mart_logo.png';

  /// Width / height of the trimmed asset (1200 x 358).
  static const double aspectRatio = 1200 / 358;

  final double height;

  const AppLogo({super.key, this.height = 32});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      width: height * aspectRatio,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Nukkad Mart',
    );
  }
}
