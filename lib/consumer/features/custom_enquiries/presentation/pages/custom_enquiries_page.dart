import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/custom_enquiries/presentation/providers/custom_enquiry_providers.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_widgets.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/widgets/fallback_back.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';

/// "Custom enquiries" of the customer: requests for a product they could not
/// find, sent to every shop selling in that category.
class CustomEnquiriesPage extends ConsumerWidget {
  const CustomEnquiriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enquiries = ref.watch(myCustomEnquiriesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: fallbackBackButton(context, AppRoutes.inquiries),
        title: const Text('Custom enquiries'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.customEnquiryNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New custom enquiry'),
      ),
      body: AsyncValueView<List<CustomEnquiry>>(
        value: enquiries,
        onRetry: () => ref.invalidate(myCustomEnquiriesProvider),
        data: (list) => list.isEmpty
            ? EmptyState(
                icon: Icons.campaign_outlined,
                title: 'Can\'t find a product?',
                message:
                    'Describe what you need (add a photo or video if you can). '
                    'Shops that sell it will see your request and contact you.',
                actionLabel: 'Post a custom enquiry',
                onAction: () => context.push(AppRoutes.customEnquiryNew),
              )
            : RefreshIndicator(
                onRefresh: () => ref.refresh(myCustomEnquiriesProvider.future),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.screen,
                    AppSpacing.screen,
                    96,
                  ),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, i) => CustomEnquiryCard(enquiry: list[i]),
                ),
              ),
      ),
    );
  }
}

class CustomEnquiryCard extends StatelessWidget {
  final CustomEnquiry enquiry;

  const CustomEnquiryCard({super.key, required this.enquiry});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: AppRadius.lgAll,
        onTap: () => context.push(AppRoutes.customEnquiryDetail(enquiry.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      enquiry.categoryLabel.isEmpty
                          ? 'Custom enquiry'
                          : enquiry.categoryLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                  ),
                  CustomEnquiryStatusChip(status: enquiry.status),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                enquiry.message,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (enquiry.hasImage) ...[
                    const Icon(
                      Icons.photo_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (enquiry.hasVideo) ...[
                    const Icon(
                      Icons.videocam_outlined,
                      size: 17,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  const Spacer(),
                  Text(
                    Formatters.date(enquiry.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
