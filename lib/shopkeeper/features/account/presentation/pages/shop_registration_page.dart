import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/widgets/shop_form_sections.dart';

/// 4-step shop registration: Owner -> Shop -> Location -> Review.
class ShopRegistrationPage extends ConsumerStatefulWidget {
  const ShopRegistrationPage({super.key});

  @override
  ConsumerState<ShopRegistrationPage> createState() =>
      _ShopRegistrationPageState();
}

class _ShopRegistrationPageState extends ConsumerState<ShopRegistrationPage> {
  static const _titles = [
    'Owner details',
    'Shop details',
    'Location & contact',
    'Review & submit',
  ];

  final _data = ShopFormData();
  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());
  final _scroll = ScrollController();
  int _step = 0;
  bool _confirmed = false;
  bool _submitting = false;
  bool _done = false;

  /// The number was verified by OTP before registering: use it as is.
  bool _mobileLocked = false;

  @override
  void initState() {
    super.initState();
    final phone = ref
        .read(sharedPreferencesProvider)
        .getString(PrefKeys.customerSession);
    if (phone != null && phone.length == 10) {
      _data.mobile.text = phone;
      _mobileLocked = true;
    }
  }

  @override
  void dispose() {
    _data.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _goTo(int step) {
    setState(() => _step = step);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step < 3) {
      if (!(_formKeys[_step].currentState?.validate() ?? false)) return;
      _goTo(_step + 1);
    } else {
      _submit();
    }
  }

  void _back() {
    if (_step == 0) {
      // Reached via "go" after OTP verification: nothing to pop then.
      context.canPop() ? context.pop() : context.go(AppRoutes.home);
    } else {
      _goTo(_step - 1);
    }
  }

  Future<void> _submit() async {
    if (!_confirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm that the details are correct'),
        ),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await _data.ensurePosition(); // address -> map position if not pinned
      final now = DateTime.now();
      await ref
          .read(shopAccountProvider.notifier)
          .register(
            _data.toAccount(
              id: 'shop_${now.millisecondsSinceEpoch}',
              createdAt: now,
            ),
            aadharCardPath: _data.aadharCard?.path,
            panCardPath: _data.panCard?.path,
            logoPath: _data.logo?.path,
            bannerPaths: [for (final b in _data.banners) b.path],
          );
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return const _SuccessView();

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Register your shop'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _back,
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: _StepHeader(step: _step, titles: _titles),
          ),
        ),
        body: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: switch (_step) {
            0 => Form(
              key: _formKeys[0],
              child: OwnerDetailsSection(
                data: _data,
                mobileEditable: !_mobileLocked,
              ),
            ),
            1 => Form(
              key: _formKeys[1],
              child: ShopDetailsSection(
                data: _data,
                onChanged: () => setState(() {}),
              ),
            ),
            2 => Form(
              key: _formKeys[2],
              child: ShopLocationSection(
                data: _data,
                onChanged: () => setState(() {}),
              ),
            ),
            _ => _ReviewStep(
              data: _data,
              confirmed: _confirmed,
              onConfirmChanged: (v) => setState(() => _confirmed = v),
              onEdit: _goTo,
            ),
          },
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: SecondaryButton(label: 'Back', onPressed: _back),
                    ),
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _step < 3 ? 'Continue' : 'Submit for review',
                      icon: _step < 3 ? null : Icons.send_rounded,
                      isLoading: _submitting,
                      onPressed: _next,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  final int step;
  final List<String> titles;

  const _StepHeader({required this.step, required this.titles});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < titles.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 5,
                    decoration: BoxDecoration(
                      color: i <= step ? AppColors.primary : AppColors.border,
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Step ${step + 1} of ${titles.length} · ${titles[step]}',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewStep extends StatelessWidget {
  final ShopFormData data;
  final bool confirmed;
  final ValueChanged<bool> onConfirmChanged;
  final ValueChanged<int> onEdit;

  const _ReviewStep({
    required this.data,
    required this.confirmed,
    required this.onConfirmChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final email = data.email.text.trim();
    final hours = data.openHours.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ReviewCard(
          title: 'Owner details',
          onEdit: () => onEdit(0),
          rows: [
            ('Name', data.ownerName.text.trim()),
            ('Mobile', Formatters.phone(data.mobile.text)),
            if (email.isNotEmpty) ('Email', email),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _ReviewCard(
          title: 'Shop details',
          onEdit: () => onEdit(1),
          rows: [
            ('Shop name', data.shopName.text.trim()),
            ('Category', data.categoryName.isEmpty ? '-' : data.categoryName),
            ('About', data.description.text.trim()),
            if (hours.isNotEmpty) ('Hours', hours),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _ReviewCard(
          title: 'Location & contact',
          onEdit: () => onEdit(2),
          rows: [
            ('Address', data.area.text.trim()),
            ('City', '${data.city.text.trim()} - ${data.pincode.text.trim()}'),
            ('State', data.state ?? '-'),
            ('WhatsApp', Formatters.phone(data.whatsappNumber)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.infoSoft,
            borderRadius: AppRadius.mdAll,
            border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.info,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Your shop will be reviewed by the Nukkad Mart team before customers can see it. '
                  'You can add products while it is under review.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Material(
          color: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            value: confirmed,
            onChanged: (v) => onConfirmChanged(v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
            ),
            activeColor: AppColors.primary,
            title: Text(
              'I confirm these details are correct and I am the owner / authorised person of this shop.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final String title;
  final VoidCallback onEdit;
  final List<(String, String)> rows;

  const _ReviewCard({
    required this.title,
    required this.onEdit,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.titleSmall)),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
              ),
            ],
          ),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(r.$1, style: AppTextStyles.bodySmall),
                  ),
                  Expanded(
                    child: Text(
                      r.$2,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(
                    color: AppColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppColors.success,
                    size: 46,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Shop registered!', style: AppTextStyles.headline),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Your shop is under review. Meanwhile, add your products so customers can '
                  'find them as soon as your shop is live.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  label: 'Go to dashboard',
                  onPressed: () => context.go(AppRoutes.shopkeeperDashboard),
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'Add first product',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    context.go(AppRoutes.shopkeeperProducts);
                    context.push(AppRoutes.shopkeeperAddProduct);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
