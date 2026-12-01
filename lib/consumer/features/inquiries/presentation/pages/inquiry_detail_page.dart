import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/price_text.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/widgets/vendor_contact_actions.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/providers/inquiry_providers.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/widgets/inquiry_widgets.dart';

class InquiryDetailPage extends ConsumerWidget {
  final String inquiryId;

  const InquiryDetailPage({super.key, required this.inquiryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inquiry = ref.watch(inquiryByIdProvider(inquiryId));

    return Scaffold(
      appBar: AppBar(title: const Text('Inquiry details')),
      body: AsyncValueView<Inquiry?>(
        value: inquiry,
        onRetry: () => ref.invalidate(inquiriesProvider),
        data: (i) => i == null
            ? const EmptyState(
                icon: Icons.forum_outlined,
                title: 'Inquiry not found',
                message: 'This inquiry is no longer available.',
              )
            : _Details(inquiry: i),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  final Inquiry inquiry;

  const _Details({required this.inquiry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendor = ref.watch(vendorByIdProvider(inquiry.vendorId)).value;
    final status = inquiry.status;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        // Status
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: status.color.withValues(alpha: 0.07),
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: status.color.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(status.icon, color: status.color, size: 28),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InquiryStatusChip(status: status),
                    const SizedBox(height: 6),
                    Text(
                      status.description,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Product
        _Card(
          title: inquiry.lineItems.length > 1
              ? 'Products (${inquiry.lineItems.length})'
              : 'Product',
          child: inquiry.lineItems.length > 1
              ? _ItemsList(items: inquiry.lineItems)
              : InkWell(
                  onTap: () =>
                      context.push(AppRoutes.productDetail(inquiry.productId)),
                  child: Row(
                    children: [
                      AppNetworkImage(
                        url: inquiry.productImage,
                        width: 64,
                        height: 64,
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
                            const SizedBox(height: 4),
                            PriceText(price: inquiry.productPrice),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Your enquiry
        _Card(
          title: 'Your enquiry',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                inquiry.message,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              _kv('Inquiry ID', inquiry.id.toUpperCase()),
              _kv('Submitted', Formatters.dateTime(inquiry.createdAt)),
              _kv('Name', inquiry.customerName),
              _kv('Mobile', Formatters.phone(inquiry.mobile)),
              _kv('City', inquiry.city),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Vendor
        _Card(
          title: 'Vendor',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => context.push(AppRoutes.vendor(inquiry.vendorId)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        inquiry.vendorName,
                        style: AppTextStyles.titleSmall,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
              ),
              if (vendor != null) ...[
                const SizedBox(height: 2),
                Text(vendor.location, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppSpacing.md),
                VendorContactActions(
                  vendor: vendor,
                  whatsAppMessage:
                      'Hi ${vendor.shopName}, following up on my Nukkad Mart enquiry for '
                      '"${inquiry.productName}".',
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 96, child: Text(k, style: AppTextStyles.bodySmall)),
        Expanded(
          child: Text(
            v,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;

  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

/// Product lines of a cart enquiry (several products of one shop).
class _ItemsList extends StatelessWidget {
  final List<InquiryItem> items;

  const _ItemsList({required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final i in items)
          InkWell(
            onTap: () => context.push(AppRoutes.productDetail(i.productId)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  AppNetworkImage(
                    url: i.image,
                    width: 48,
                    height: 48,
                    borderRadius: AppRadius.mdAll,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      i.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${i.quantity} × ${Formatters.inr(i.price)}',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
