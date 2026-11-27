import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';

extension ShopInquiryStatusUi on ShopInquiryStatus {
  Color get color => switch (this) {
    ShopInquiryStatus.newInquiry => AppColors.info,
    ShopInquiryStatus.contacted => AppColors.warning,
    ShopInquiryStatus.converted => AppColors.success,
    ShopInquiryStatus.rejected => AppColors.error,
  };

  IconData get icon => switch (this) {
    ShopInquiryStatus.newInquiry => Icons.fiber_new_outlined,
    ShopInquiryStatus.contacted => Icons.phone_in_talk_outlined,
    ShopInquiryStatus.converted => Icons.check_circle_outline_rounded,
    ShopInquiryStatus.rejected => Icons.cancel_outlined,
  };
}

/// "2h ago", "3d ago", else the date.
String timeAgo(DateTime t, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(t);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return Formatters.date(t);
}

class ShopInquiryCard extends StatelessWidget {
  final ShopInquiry inquiry;

  const ShopInquiryCard({super.key, required this.inquiry});

  @override
  Widget build(BuildContext context) {
    final isNew = inquiry.status == ShopInquiryStatus.newInquiry;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(
          color: isNew
              ? AppColors.info.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            context.push(AppRoutes.shopkeeperInquiryDetail(inquiry.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InitialsAvatar(name: inquiry.customerName, size: 40),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          inquiry.customerName,
                          style: AppTextStyles.titleSmall,
                        ),
                        Text(
                          '${inquiry.city} · ${timeAgo(inquiry.createdAt)}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(
                    label: inquiry.status.label,
                    color: inquiry.status.color,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Row(
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      inquiry.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                inquiry.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
