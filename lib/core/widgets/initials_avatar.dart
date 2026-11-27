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

  const InitialsAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 44,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primarySoft,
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
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.36,
              ),
            ),
    );
  }
}
