import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_widgets.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_custom_enquiry_providers.dart';

/// Highlighted block at the top of the shop's Inquiries: customers asking for
/// products the shop sells ("custom enquiries"). Warm tint + badge so it
/// stands out from the normal product inquiries below.
class CustomEnquirySection extends ConsumerStatefulWidget {
  const CustomEnquirySection({super.key});

  @override
  ConsumerState<CustomEnquirySection> createState() =>
      _CustomEnquirySectionState();
}

class _CustomEnquirySectionState extends ConsumerState<CustomEnquirySection> {
  static const _collapsedCount = 3;
  bool _showAll = false;

  static final _accent = AppColors.warning;

  @override
  Widget build(BuildContext context) {
    final enquiries = ref.watch(shopCustomEnquiriesProvider);
    final open = ref.watch(openCustomEnquiryCountProvider);

    return Container(
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.08),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: _accent.withValues(alpha: 0.5), width: 1.4),
      ),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.campaign_rounded, color: _accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Custom enquiries',
                  style: AppTextStyles.titleMedium,
                ),
              ),
              if (open > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.error,
                    borderRadius: AppRadius.pillAll,
                  ),
                  child: Text(
                    '$open new',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Customers asking for products you sell. Reply fast to win the sale.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          enquiries.when(
            skipLoadingOnReload: true,
            loading: () => const Shimmer(
              child: Column(
                children: [
                  SkeletonBox(width: double.infinity, height: 64, radius: 12),
                  SizedBox(height: 8),
                  SkeletonBox(width: double.infinity, height: 64, radius: 12),
                ],
              ),
            ),
            error: (e, _) => Row(
              children: [
                Expanded(
                  child: Text(
                    e.toString(),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(shopCustomEnquiriesProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
            data: (list) {
              if (list.isEmpty) {
                return Text(
                  'No custom enquiries yet. When a customer asks for something in your categories, it shows up here.',
                  style: AppTextStyles.bodyMedium,
                );
              }
              // Open ones first (they need a reply), newest first.
              final sorted = [...list]
                ..sort((a, b) {
                  final byStatus = a.status.index.compareTo(b.status.index);
                  return byStatus != 0
                      ? byStatus
                      : b.createdAt.compareTo(a.createdAt);
                });
              final shown = _showAll
                  ? sorted
                  : sorted.take(_collapsedCount).toList();
              return Column(
                children: [
                  for (final e in shown) ...[
                    _Row(enquiry: e),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (sorted.length > _collapsedCount)
                    TextButton(
                      onPressed: () => setState(() => _showAll = !_showAll),
                      child: Text(
                        _showAll ? 'Show less' : 'View all (${sorted.length})',
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final CustomEnquiry enquiry;

  const _Row({required this.enquiry});

  @override
  Widget build(BuildContext context) {
    final isOpen = enquiry.status == CustomEnquiryStatus.open;
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(
          color: isOpen ? AppColors.warning : AppColors.border,
          width: isOpen ? 1.2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: () =>
            context.push(AppRoutes.shopkeeperCustomEnquiry(enquiry.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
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
              const SizedBox(height: 4),
              Text(
                enquiry.message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (enquiry.hasImage) ...[
                    const Icon(
                      Icons.photo_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  if (enquiry.hasVideo) ...[
                    const Icon(
                      Icons.videocam_outlined,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      [
                        enquiry.consumerName,
                        enquiry.consumerCity,
                        Formatters.date(enquiry.createdAt),
                      ].where((s) => s.isNotEmpty).join(' · '),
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
      ),
    );
  }
}
