import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/core/widgets/price_text.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/products/domain/product.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/providers/profile_provider.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';
import 'package:nukkad_mart/consumer/features/inquiries/presentation/providers/inquiry_providers.dart';

/// "Enquiry Now" form. Product and vendor IDs are taken from the product
/// internally — the customer only fills contact details and a message.
class InquiryFormPage extends ConsumerWidget {
  final String productId;

  const InquiryFormPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productByIdProvider(productId));
    return Scaffold(
      appBar: AppBar(title: const Text('Send enquiry')),
      body: AsyncValueView<Product?>(
        value: product,
        onRetry: () => ref.invalidate(productByIdProvider(productId)),
        data: (p) => p == null
            ? const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Product not available',
                message:
                    'You can\'t send an enquiry for this product right now.',
              )
            : _InquiryForm(product: p),
      ),
    );
  }
}

class _InquiryForm extends ConsumerStatefulWidget {
  final Product product;

  const _InquiryForm({required this.product});

  @override
  ConsumerState<_InquiryForm> createState() => _InquiryFormState();
}

class _InquiryFormState extends ConsumerState<_InquiryForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _city = TextEditingController();
  late final _message = TextEditingController(
    text:
        'Hi, I\'m interested in "${widget.product.name}". Please share availability and best price.',
  );
  bool _submitting = false;
  Inquiry? _submitted;

  @override
  void initState() {
    super.initState();
    // Prefill from the customer's profile as soon as it is loaded
    // (only empty fields, so nothing the user typed is overwritten).
    ref.listenManual(profileProvider, (_, next) {
      final profile = next.value;
      if (profile == null) return;
      if (_name.text.isEmpty) _name.text = profile.name;
      if (_mobile.text.isEmpty) _mobile.text = profile.mobile;
      if (_city.text.isEmpty) _city.text = profile.city;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    for (final c in [_name, _mobile, _city, _message]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);
    try {
      final inquiry = await ref
          .read(inquiriesProvider.notifier)
          .submit(
            InquiryRequest(
              productId: widget.product.id,
              vendorId: widget.product.vendorId,
              customerName: _name.text.trim(),
              mobile: _mobile.text.trim(),
              city: _city.text.trim(),
              message: _message.text.trim(),
            ),
          );
      if (mounted) setState(() => _submitted = inquiry);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not send your enquiry. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted != null) return _SuccessView(inquiry: _submitted!);

    final p = widget.product;
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                // Product being enquired about
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.lgAll,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      AppNetworkImage(
                        url: p.primaryImage,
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
                              p.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(p.vendorName, style: AppTextStyles.bodySmall),
                            const SizedBox(height: 4),
                            PriceText(price: p.price, mrp: p.mrp),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Your details', style: AppTextStyles.titleMedium),
                const SizedBox(height: 2),
                Text(
                  'The vendor will use these to contact you.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Customer name',
                  hint: 'Full name',
                  controller: _name,
                  isRequired: true,
                  validator: Validators.name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Mobile number',
                  hint: '10-digit mobile number',
                  controller: _mobile,
                  isRequired: true,
                  validator: Validators.mobile,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  prefixText: '+91  ',
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'City',
                  hint: 'e.g. Jaipur',
                  controller: _city,
                  isRequired: true,
                  validator: Validators.city,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: Icons.location_city_outlined,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Message',
                  hint:
                      'Quantity, colour, delivery or any question for the vendor',
                  controller: _message,
                  isRequired: true,
                  validator: Validators.message,
                  maxLines: 4,
                  maxLength: 500,
                  textCapitalization: TextCapitalization.sentences,
                ),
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
                  label: 'Submit enquiry',
                  icon: Icons.send_rounded,
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final Inquiry inquiry;

  const _SuccessView({required this.inquiry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.successSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 44,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text('Enquiry sent!', style: AppTextStyles.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${inquiry.vendorName} has received your enquiry for "${inquiry.productName}" '
              'and will contact you on +91 ${inquiry.mobile}.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'View my inquiries',
              onPressed: () => context.go(AppRoutes.inquiries),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: 'Continue browsing',
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
