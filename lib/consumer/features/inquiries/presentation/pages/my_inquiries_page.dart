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
      appBar: AppBar(title: const Text('My Inquiries')),
      body: AsyncValueView<List<Inquiry>>(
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
                        message:
                            'No inquiries with status "${_status!.label}".',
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
      ),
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
