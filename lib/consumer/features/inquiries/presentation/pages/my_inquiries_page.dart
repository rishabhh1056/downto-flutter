import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/providers/inquiry_providers.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/widgets/inquiry_widgets.dart';

class MyInquiriesPage extends ConsumerStatefulWidget {
  const MyInquiriesPage({super.key});

  @override
  ConsumerState<MyInquiriesPage> createState() => _MyInquiriesPageState();
}

class _MyInquiriesPageState extends ConsumerState<MyInquiriesPage> {
  InquiryStatus? _status;

  @override
  Widget build(BuildContext context) {
    final inquiries = ref.watch(inquiriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Inquiries'),
        actions: [
          // Can't find a product? Ask all matching shops at once.
          TextButton.icon(
            onPressed: () => context.push(AppRoutes.customEnquiries),
            icon: const Icon(Icons.campaign_outlined, size: 18),
            label: const Text('Custom enquiry'),
          ),
        ],
      ),
      body: Column(
        children: [
          const _CustomEnquiryBanner(),
          Expanded(child: _list(context, inquiries)),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, AsyncValue<List<Inquiry>> inquiries) {
    return AsyncValueView<List<Inquiry>>(
      value: inquiries,
      onRetry: () => ref.invalidate(inquiriesProvider),
      data: (all) {
        if (all.isEmpty) {
          return EmptyState(
            icon: Icons.forum_outlined,
            title: 'No inquiries yet',
            message:
                'Tap "Enquiry Now" on any product to ask the vendor about price or availability.',
            actionLabel: 'Browse products',
            onAction: () => context.go(AppRoutes.home),
          );
        }
        final list = _status == null
            ? all
            : all.where((i) => i.status == _status).toList();
        return Column(
          children: [
            Container(
              color: AppColors.surface,
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                  vertical: AppSpacing.sm + 2,
                ),
                children: [
                  _chip('All (${all.length})', null),
                  for (final s in InquiryStatus.values)
                    _chip(
                      '${s.label} (${all.where((i) => i.status == s).length})',
                      s,
                    ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: list.isEmpty
                  ? EmptyState(
                      icon: Icons.filter_alt_off_outlined,
                      title: 'Nothing here',
                      message: 'No inquiries with status "${_status!.label}".',
                    )
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(inquiriesProvider.future),
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.screen),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.gridGap),
                        itemBuilder: (_, i) => InquiryCard(inquiry: list[i]),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _chip(String label, InquiryStatus? status) {
    final selected = _status == status;
    final color = status?.color ?? AppColors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: color.withValues(alpha: 0.1),
        side: BorderSide(color: selected ? color : AppColors.border),
        labelStyle: TextStyle(
          fontSize: 12.5,
          color: selected ? color : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        ),
        onSelected: (_) => setState(() => _status = status),
      ),
    );
  }
}

/// Entry to the custom-enquiry flow, always visible above the list.
class _CustomEnquiryBanner extends StatelessWidget {
  const _CustomEnquiryBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.md,
        AppSpacing.screen,
        AppSpacing.xs,
      ),
      child: Material(
        color: AppColors.warning.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: AppColors.warning.withValues(alpha: 0.4)),
        ),
        child: InkWell(
          borderRadius: AppRadius.lgAll,
          onTap: () => context.push(AppRoutes.customEnquiries),
          child: const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(Icons.campaign_rounded, color: AppColors.warning),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Can\'t find a product?',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Post a custom enquiry and matching shops will contact you.',
                        style: TextStyle(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
