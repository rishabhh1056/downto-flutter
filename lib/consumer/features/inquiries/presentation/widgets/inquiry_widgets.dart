import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';

extension InquiryStatusUi on InquiryStatus {
  Color get color => switch (this) {
    InquiryStatus.newInquiry => AppColors.info,
    InquiryStatus.contacted => AppColors.warning,
    InquiryStatus.converted => AppColors.success,
    InquiryStatus.rejected => AppColors.error,
  };

  IconData get icon => switch (this) {
    InquiryStatus.newInquiry => Icons.fiber_new_outlined,
    InquiryStatus.contacted => Icons.phone_in_talk_outlined,
    InquiryStatus.converted => Icons.check_circle_outline_rounded,
    InquiryStatus.rejected => Icons.cancel_outlined,
  };

  String get description => switch (this) {
    InquiryStatus.newInquiry =>
      'Sent to the vendor. They will contact you soon.',
    InquiryStatus.contacted =>
      'The vendor has contacted you about this inquiry.',
    InquiryStatus.converted => 'Great! This inquiry turned into a purchase.',
    InquiryStatus.rejected => 'The vendor could not fulfil this inquiry.',
  };
}

class InquiryStatusChip extends StatelessWidget {
  final InquiryStatus status;

  const InquiryStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) =>
      StatusChip(label: status.label, color: status.color);
}

class InquiryCard extends StatelessWidget {
  final Inquiry inquiry;

  const InquiryCard({super.key, required this.inquiry});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.inquiryDetail(inquiry.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppNetworkImage(
                url: inquiry.productImage,
                width: 72,
                height: 72,
                borderRadius: AppRadius.mdAll,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inquiry.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      inquiry.vendorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        InquiryStatusChip(status: inquiry.status),
                        const Spacer(),
                        // Flexible: never overflows on narrow cards.
                        Flexible(
                          child: Text(
                            Formatters.date(inquiry.createdAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
