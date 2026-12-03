import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_widgets.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_custom_enquiry_providers.dart';

/// One custom enquiry: what the customer wants (text, photo, video), their
/// contact, and the status the shop sets (open / responded / closed).
class ShopCustomEnquiryDetailPage extends ConsumerWidget {
  final String enquiryId;

  const ShopCustomEnquiryDetailPage({super.key, required this.enquiryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(shopCustomEnquiriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Custom enquiry')),
      body: AsyncValueView<List<CustomEnquiry>>(
        value: list,
        onRetry: () => ref.invalidate(shopCustomEnquiriesProvider),
        data: (all) {
          final e = all.where((x) => x.id == enquiryId).firstOrNull;
          return e == null
              ? const EmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'Enquiry not found',
                  message: 'This enquiry is no longer available.',
                )
              : _Details(enquiry: e);
        },
      ),
    );
  }
}

class _Details extends ConsumerStatefulWidget {
  final CustomEnquiry enquiry;

  const _Details({required this.enquiry});

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  CustomEnquiryStatus? _updating;

  Future<void> _setStatus(CustomEnquiryStatus status) async {
    if (status == widget.enquiry.status) return;
    setState(() => _updating = status);
    try {
      await ref
          .read(shopCustomEnquiriesProvider.notifier)
          .updateStatus(widget.enquiry.id, status);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Marked as ${status.label}')));
      }
    } catch (e) {
      // The status stays as it was.
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _updating = null);
    }
  }

  /// Contacting the customer about an open request marks it as responded.
  void _afterContact() {
    if (widget.enquiry.status == CustomEnquiryStatus.open) {
      _setStatus(CustomEnquiryStatus.responded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.enquiry;
    final shopName = ref.watch(shopAccountProvider)?.shopName ?? 'our shop';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        // Customer
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  InitialsAvatar(name: e.consumerName, size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.consumerName.isEmpty ? 'Customer' : e.consumerName,
                          style: AppTextStyles.titleMedium,
                        ),
                        if (e.consumerPhone.isNotEmpty)
                          Text(
                            Formatters.phone(e.consumerPhone),
                            style: AppTextStyles.bodyMedium,
                          ),
                        Text(
                          [
                            e.consumerCity,
                            Formatters.dateTime(e.createdAt),
                          ].where((s) => s.isNotEmpty).join(' · '),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomEnquiryStatusChip(status: e.status),
                ],
              ),
              if (e.consumerPhone.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Call',
                        icon: Icons.call_outlined,
                        onPressed: () {
                          ContactLauncher.call(context, e.consumerPhone);
                          _afterContact();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SecondaryButton(
                        label: 'WhatsApp',
                        icon: FontAwesomeIcons.whatsapp,
                        color: AppColors.whatsapp,
                        onPressed: () {
                          ContactLauncher.whatsApp(
                            context,
                            e.consumerPhone,
                            message:
                                'Hi ${e.consumerName}, this is $shopName on Nukkad Mart. '
                                'About your enquiry: "${e.message}"',
                          );
                          _afterContact();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Request
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'LOOKING FOR',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 4),
              if (e.categoryLabel.isNotEmpty)
                Text(e.categoryLabel, style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(e.message, style: AppTextStyles.bodyLarge),
              if (e.hasImage || e.hasVideo) ...[
                const SizedBox(height: AppSpacing.lg),
                CustomEnquiryMedia(enquiry: e),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Status
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Update status', style: AppTextStyles.titleSmall),
              const SizedBox(height: 2),
              Text(
                'Mark it responded once you contacted the customer, and closed when it is done.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final s in CustomEnquiryStatus.values)
                    ChoiceChip(
                      label: _updating == s
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(s.label),
                      selected: e.status == s,
                      showCheckmark: false,
                      selectedColor: s.color.withValues(alpha: 0.12),
                      side: BorderSide(
                        color: e.status == s ? s.color : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        color: e.status == s ? s.color : AppColors.textPrimary,
                        fontWeight: e.status == s
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      onSelected: _updating != null
                          ? null
                          : (_) => _setStatus(s),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
