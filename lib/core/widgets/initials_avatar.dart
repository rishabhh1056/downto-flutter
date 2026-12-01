import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'app_network_image.dart';

/// Circular avatar: image when available, otherwise initials on a tinted disc.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final bool bordered;

  /// Brand colour for the initials disc (shop colour); default app colour if null.
  final Color? tint;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 44,
    this.bordered = false,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: tint == null
            ? AppColors.primarySoft
            : tint!.withValues(alpha: 0.16),
        border: bordered
            ? Border.all(color: AppColors.surface, width: 3)
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: hasImage
          ? AppNetworkImage(url: imageUrl, width: size, height: size)
          : Text(
              Formatters.initials(name),
              style: TextStyle(
                color: tint ?? AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.36,
              ),
            ),
    );
  }
}
