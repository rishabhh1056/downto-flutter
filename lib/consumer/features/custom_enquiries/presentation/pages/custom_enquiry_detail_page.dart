import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/custom_enquiries/presentation/providers/custom_enquiry_providers.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/widgets/fallback_back.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_widgets.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';

/// One custom enquiry of the customer: what they asked, media, status, delete.
class CustomEnquiryDetailPage extends ConsumerWidget {
  final String enquiryId;

  const CustomEnquiryDetailPage({super.key, required this.enquiryId});

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this enquiry?'),
        content: const Text(
          'Shops will no longer see it. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    try {
      await ref.read(myCustomEnquiriesProvider.notifier).delete(enquiryId);
      if (context.mounted) context.pop();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(myCustomEnquiriesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: fallbackBackButton(context, AppRoutes.inquiries),
        title: const Text('Custom enquiry'),
        actions: [
          IconButton(
            tooltip: 'Delete',
            onPressed: () => _delete(context, ref),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: AsyncValueView<List<CustomEnquiry>>(
        value: list,
        onRetry: () => ref.invalidate(myCustomEnquiriesProvider),
        data: (all) {
          final e = all.where((x) => x.id == enquiryId).firstOrNull;
          if (e == null) {
            return const EmptyState(
              icon: Icons.campaign_outlined,
              title: 'Enquiry not found',
              message: 'This enquiry is no longer available.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      e.categoryLabel.isEmpty
                          ? 'Custom enquiry'
                          : e.categoryLabel,
                      style: AppTextStyles.titleLarge,
                    ),
                  ),
                  CustomEnquiryStatusChip(status: e.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Sent ${Formatters.dateTime(e.createdAt)}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(e.message, style: AppTextStyles.bodyLarge),
              ),
              if (e.hasImage || e.hasVideo) ...[
                const SizedBox(height: AppSpacing.lg),
                CustomEnquiryMedia(enquiry: e),
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(switch (e.status) {
                CustomEnquiryStatus.open =>
                  'Waiting for shops to respond. They will contact you on your mobile number.',
                CustomEnquiryStatus.responded =>
                  'A shop has responded to your enquiry.',
                CustomEnquiryStatus.closed => 'This enquiry is closed.',
              }, style: AppTextStyles.bodyMedium),
            ],
          );
        },
      ),
    );
  }
}
