import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_custom_enquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/widgets/custom_enquiry_section.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/widgets/shop_inquiry_widgets.dart';

/// Enquiries received from customers: a highlighted "Custom enquiries" block
/// on top (customers asking for products the shop sells), then the normal
/// product inquiries, filterable by status.
class ShopInquiriesPage extends ConsumerStatefulWidget {
  const ShopInquiriesPage({super.key});

  @override
  ConsumerState<ShopInquiriesPage> createState() => _ShopInquiriesPageState();
}

class _ShopInquiriesPageState extends ConsumerState<ShopInquiriesPage> {
  ShopInquiryStatus? _status;

  Future<void> _refresh() async {
    await Future.wait([
      ref.refresh(shopInquiriesProvider.future),
      _refreshCustom(),
    ]);
  }

  /// The custom-enquiry block shows its own error: it must not fail the page.
  Future<void> _refreshCustom() async {
    try {
      // ignore: unused_result
      await ref.refresh(shopCustomEnquiriesProvider.future);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final inquiries = ref.watch(shopInquiriesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Inquiries')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            const CustomEnquirySection(),
            const SizedBox(height: AppSpacing.xl),
            Text('Product inquiries', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            ..._productInquiries(inquiries),
          ],
        ),
      ),
    );
  }

  List<Widget> _productInquiries(AsyncValue<List<ShopInquiry>> inquiries) {
    return inquiries.when(
      skipLoadingOnReload: true,
      loading: () => const [ShopCardsSkeleton(itemCount: 2, scrollable: false)],
      error: (_, _) => [
        SizedBox(
          height: 260,
          child: ErrorState(
            onRetry: () => ref.invalidate(shopInquiriesProvider),
          ),
        ),
      ],
      data: (all) {
        if (all.isEmpty) {
          return const [
            SizedBox(
              height: 260,
              child: EmptyState(
                icon: Icons.forum_outlined,
                title: 'No inquiries yet',
                message:
                    'When customers enquire about your products, they will appear here.',
              ),
            ),
          ];
        }
        final list = _status == null
            ? all
            : all.where((e) => e.status == _status).toList();
        return [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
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
          const SizedBox(height: AppSpacing.sm),
          if (list.isEmpty)
            SizedBox(
              height: 220,
              child: EmptyState(
                icon: Icons.filter_alt_off_outlined,
                title: 'Nothing here',
                message: 'No inquiries with status "${_status!.label}".',
              ),
            )
          else
            for (final e in list) ...[
              ShopInquiryCard(inquiry: e),
              const SizedBox(height: AppSpacing.gridGap),
            ],
        ];
      },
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
