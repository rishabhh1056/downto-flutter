import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/widgets/shop_form_sections.dart';

/// Edit all shop details on one page (same sections as registration).
class EditShopPage extends ConsumerWidget {
  const EditShopPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(shopAccountProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit shop')),
      body: account == null
          ? const SizedBox.shrink()
          : _EditShopForm(account: account),
    );
  }
}

class _EditShopForm extends ConsumerStatefulWidget {
  final ShopAccount account;

  const _EditShopForm({required this.account});

  @override
  ConsumerState<_EditShopForm> createState() => _EditShopFormState();
}

class _EditShopFormState extends ConsumerState<_EditShopForm> {
  final _formKey = GlobalKey<FormState>();
  late final _data = ShopFormData.fromAccount(widget.account);
  bool _saving = false;

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      await _data.ensurePosition();
      final a = widget.account;
      final saved = await ref
          .read(shopAccountProvider.notifier)
          .update(
            _data.toAccount(id: a.id, createdAt: a.createdAt, status: a.status),
            logoPath: _data.logo?.path,
            bannerPaths: [for (final b in _data.banners) b.path],
            removeBannerUrls: _data.removedBannerUrls,
          );
      if (!mounted) return;
      final kept = _data.removedBannerUrls.where(saved.bannerUrls.contains);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            kept.isEmpty
                ? 'Shop details updated'
                : 'Shop details updated, but the server kept the banner you removed.',
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    void refresh() => setState(() {});
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                const _SectionTitle('Owner details'),
                OwnerDetailsSection(data: _data, mobileEditable: false),
                const SizedBox(height: AppSpacing.xxl),
                const _SectionTitle('Shop details'),
                ShopDetailsSection(data: _data, onChanged: refresh),
                const SizedBox(height: AppSpacing.xxl),
                const _SectionTitle('Location & contact'),
                ShopLocationSection(
                  data: _data,
                  onChanged: refresh,
                  showDocuments: false,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screen),
                child: PrimaryButton(
                  label: 'Save changes',
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(text, style: AppTextStyles.titleMedium),
  );
}
