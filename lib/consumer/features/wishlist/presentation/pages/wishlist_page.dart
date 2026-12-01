import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/widgets/product_collections.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/providers/profile_provider.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Inquiry Bag'),
        actions: [
          if (wishlistAsync.value?.items.isNotEmpty ?? false)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: 'Clear Inquiry Bag',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Clear Inquiry Bag?'),
                    content: const Text(
                      'Are you sure you want to remove all items from your inquiry list?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(wishlistProvider.notifier).clear();
                }
              },
            ),
        ],
      ),
      body: AsyncValueView<WishlistData>(
        value: wishlistAsync,
        onRetry: () => ref.invalidate(wishlistProvider),
        data: (wishlistData) {
          if (wishlistData.items.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your Inquiry Bag is empty',
              message:
                  'Tap the heart on any product from a shop to save it here and send a bulk inquiry.',
              actionLabel: 'Explore products',
              onAction: () => context.go(AppRoutes.home),
            );
          }

          final shop = wishlistData.shop;
          final products = wishlistData.products;

          return Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  slivers: [
                    if (shop != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.screen),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: AppRadius.lgAll,
                              border: Border.all(color: AppColors.border),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x08000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primarySoft,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.store_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            shop.name,
                                            style: AppTextStyles.titleMedium,
                                          ),
                                          if (shop.fullAddress.isNotEmpty) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              shop.fullAddress,
                                              style: AppTextStyles.bodySmall,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySoft,
                                        borderRadius: AppRadius.pillAll,
                                      ),
                                      child: Text(
                                        '${wishlistData.totalItems} Items',
                                        style: AppTextStyles.labelSmall
                                            .copyWith(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ProductSliverGrid(products: products),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.xxl),
                    ),
                  ],
                ),
              ),

              // Bottom Action Bar
              Container(
                padding: const EdgeInsets.all(AppSpacing.screen),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0C000000),
                      blurRadius: 12,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PrimaryButton(
                        label: 'Send Inquiry for all items',
                        icon: Icons.send_rounded,
                        onPressed: () {
                          _showInquiryBottomSheet(
                            context: context,
                            ref: ref,
                            shopName: shop?.name ?? 'Shop',
                            totalItems: wishlistData.totalItems,
                          );
                        },
                      ),
                      if (shop != null && shop.whatsAppNumber.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        SecondaryButton(
                          label: 'WhatsApp Shopkeeper',
                          icon: FontAwesomeIcons.whatsapp,
                          onPressed: () {
                            final msg =
                                'Hello ${shop.name}, I am interested in ${wishlistData.totalItems} products in my inquiry list on Nukkad Mart. Please confirm availability & best price.';
                            ContactLauncher.whatsApp(
                              context,
                              shop.whatsAppNumber,
                              message: msg,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showInquiryBottomSheet({
    required BuildContext context,
    required WidgetRef ref,
    required String shopName,
    required int totalItems,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) =>
          _SendWishlistInquirySheet(shopName: shopName, totalItems: totalItems),
    );
  }
}

class _SendWishlistInquirySheet extends ConsumerStatefulWidget {
  final String shopName;
  final int totalItems;

  const _SendWishlistInquirySheet({
    required this.shopName,
    required this.totalItems,
  });

  @override
  ConsumerState<_SendWishlistInquirySheet> createState() =>
      _SendWishlistInquirySheetState();
}

class _SendWishlistInquirySheetState
    extends ConsumerState<_SendWishlistInquirySheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _city = TextEditingController();
  late final _message = TextEditingController(
    text:
        'Hello ${widget.shopName}, are all ${widget.totalItems} items in my inquiry bag available in stock at your store? Please share best price.',
  );
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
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
      await ref
          .read(wishlistProvider.notifier)
          .sendInquiry(
            name: _name.text.trim(),
            phone: _mobile.text.trim(),
            city: _city.text.trim(),
            message: _message.text.trim(),
          );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Inquiry sent successfully to ${widget.shopName}!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send inquiry: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.screen,
        right: AppSpacing.screen,
        top: AppSpacing.screen,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: AppRadius.pillAll,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Send Bulk Inquiry', style: AppTextStyles.titleLarge),
              const SizedBox(height: 2),
              Text(
                'Request availability for ${widget.totalItems} items from ${widget.shopName}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Customer name',
                hint: 'Full name',
                controller: _name,
                isRequired: true,
                validator: Validators.name,
                prefixIcon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Mobile number',
                hint: '10-digit mobile number',
                controller: _mobile,
                isRequired: true,
                validator: Validators.mobile,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                prefixText: '+91  ',
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'City',
                hint: 'e.g. Patna',
                controller: _city,
                isRequired: true,
                validator: Validators.city,
                prefixIcon: Icons.location_city_outlined,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Message',
                hint: 'Any specific requirement or question',
                controller: _message,
                isRequired: true,
                validator: Validators.message,
                maxLines: 3,
                maxLength: 500,
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Submit Inquiry',
                icon: Icons.send_rounded,
                isLoading: _submitting,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}
