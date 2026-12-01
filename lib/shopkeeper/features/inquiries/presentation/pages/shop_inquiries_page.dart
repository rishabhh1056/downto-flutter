import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/widgets/shop_inquiry_widgets.dart';

/// Enquiries received from customers, filterable by status.
class ShopInquiriesPage extends ConsumerStatefulWidget {
  const ShopInquiriesPage({super.key});

  @override
  ConsumerState<ShopInquiriesPage> createState() => _ShopInquiriesPageState();
}

class _ShopInquiriesPageState extends ConsumerState<ShopInquiriesPage> {
  ShopInquiryStatus? _status;

  @override
  Widget build(BuildContext context) {
    final inquiries = ref.watch(shopInquiriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Inquiries')),
      body: AsyncValueView<List<ShopInquiry>>(
        value: inquiries,
        onRetry: () => ref.invalidate(shopInquiriesProvider),
        data: (all) {
          if (all.isEmpty) {
            return const EmptyState(
              icon: Icons.forum_outlined,
              title: 'No inquiries yet',
              message:
                  'When customers enquire about your products, they will appear here.',
            );
          }
          final list = _status == null
              ? all
              : all.where((e) => e.status == _status).toList();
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
                    for (final s in ShopInquiryStatus.selectable)
                      _chip(
                        '${s.label} (${all.where((e) => e.status == s).length})',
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
                        onRefresh: () =>
                            ref.refresh(shopInquiriesProvider.future),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.screen),
                          itemCount: list.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.gridGap),
                          itemBuilder: (_, i) =>
                              ShopInquiryCard(inquiry: list[i]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chip(String label, ShopInquiryStatus? status) {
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
