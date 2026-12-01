import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/widgets/shop_inquiry_widgets.dart';

/// One enquiry: customer contact, message, product and status update.
class ShopInquiryDetailPage extends ConsumerWidget {
  final String inquiryId;

  const ShopInquiryDetailPage({super.key, required this.inquiryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inquiries = ref.watch(shopInquiriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Inquiry')),
      body: AsyncValueView<List<ShopInquiry>>(
        value: inquiries,
        onRetry: () => ref.invalidate(shopInquiriesProvider),
        data: (list) {
          final inquiry = list.where((e) => e.id == inquiryId).firstOrNull;
          return inquiry == null
              ? const EmptyState(
                  icon: Icons.forum_outlined,
                  title: 'Inquiry not found',
                  message: 'This inquiry is no longer available.',
                )
              : _Details(inquiry: inquiry);
        },
      ),
    );
  }
}

class _Details extends ConsumerStatefulWidget {
  final ShopInquiry inquiry;

  const _Details({required this.inquiry});

  @override
  ConsumerState<_Details> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<_Details> {
  ShopInquiryStatus? _updating;

  Future<void> _setStatus(ShopInquiryStatus status) async {
    if (status == widget.inquiry.status) return;
    setState(() => _updating = status);
    try {
      await ref
          .read(shopInquiriesProvider.notifier)
          .updateStatus(widget.inquiry.id, status);
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text('Marked as ${status.label}')));
      }
    } catch (e) {
      // e.g. no internet / server refused: the status stays as it was.
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _updating = null);
    }
  }

  /// Contacting a new lead moves it to "Contacted" automatically.
  void _afterContact() {
    if (widget.inquiry.status == ShopInquiryStatus.newInquiry) {
      _setStatus(ShopInquiryStatus.contacted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.inquiry;
    final shopName = ref.watch(shopAccountProvider)?.shopName ?? 'our shop';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        // Customer
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InitialsAvatar(name: e.customerName, size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.customerName, style: AppTextStyles.titleMedium),
                        Text(
                          Formatters.phone(e.mobile),
                          style: AppTextStyles.bodyMedium,
                        ),
                        Text(
                          '${e.city} · ${Formatters.dateTime(e.createdAt)}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(label: e.status.label, color: e.status.color),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Call',
                      icon: Icons.call_outlined,
                      onPressed: () {
                        ContactLauncher.call(context, e.mobile);
                        _afterContact();
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: SecondaryButton(
                      label: 'WhatsApp',
                      icon: Icons.chat_outlined,
                      color: AppColors.whatsapp,
                      onPressed: () {
                        ContactLauncher.whatsApp(
                          context,
                          e.mobile,
                          message:
                              'Hi ${e.customerName}, thank you for your enquiry about "${e.productName}" '
                              'at $shopName on Nukkad Mart.',
                        );
                        _afterContact();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Message + product
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MESSAGE',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(e.message, style: AppTextStyles.bodyLarge),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'PRODUCT',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (e.items.length > 1)
                for (final p in e.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.inventory_2_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(p.name, style: AppTextStyles.titleSmall),
                        ),
                        if (p.price > 0)
                          Text(
                            Formatters.inr(p.price),
                            style: AppTextStyles.bodySmall,
                          ),
                      ],
                    ),
                  )
              else
                InkWell(
                  onTap: e.productId == null
                      ? null
                      : () => context.push(
                          AppRoutes.shopkeeperEditProduct(e.productId!),
                        ),
                  borderRadius: AppRadius.smAll,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          e.productName,
                          style: AppTextStyles.titleSmall,
                        ),
                      ),
                      if (e.productId != null)
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Status update
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UPDATE STATUS',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Keep the status updated so you can track which enquiries became sales.',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final s in ShopInquiryStatus.selectable)
                    ChoiceChip(
                      avatar: _updating == s
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              s.icon,
                              size: 16,
                              color: e.status == s
                                  ? s.color
                                  : AppColors.textSecondary,
                            ),
                      label: Text(s.label),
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
                      onSelected: _updating == null
                          ? (_) => _setStatus(s)
                          : null,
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

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
