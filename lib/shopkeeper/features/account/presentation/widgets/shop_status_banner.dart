import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';

extension ShopStatusUi on ShopStatus {
  Color get color => switch (this) {
    ShopStatus.underReview => AppColors.warning,
    ShopStatus.approved => AppColors.success,
    ShopStatus.rejected => AppColors.error,
  };

  IconData get icon => switch (this) {
    ShopStatus.underReview => Icons.hourglass_top_rounded,
    ShopStatus.approved => Icons.verified_rounded,
    ShopStatus.rejected => Icons.error_outline_rounded,
  };

  String get message => switch (this) {
    ShopStatus.underReview =>
      'Your shop is under review. Customers will see it once the Nukkad Mart team approves it.',
    ShopStatus.approved => 'Your shop is live and visible to customers.',
    ShopStatus.rejected =>
      'Your shop could not be approved. Please update your details or contact support.',
  };
}

class ShopStatusBanner extends StatelessWidget {
  final ShopStatus status;

  const ShopStatusBanner({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.08),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: status.color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(status.icon, color: status.color, size: 22),
          const SizedBox(width: AppSpacing.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.label,
                  style: AppTextStyles.titleSmall.copyWith(color: status.color),
                ),
                const SizedBox(height: 2),
                Text(
                  status.message,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
