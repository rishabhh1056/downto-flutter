import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/category_catalog.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/constants/indian_states.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';

/// Holds the controllers for the shop form. Used by registration (step by
/// step) and by "Edit shop" (all sections on one page).
class ShopFormData {
  final ownerName = TextEditingController();
  final mobile = TextEditingController();
  final email = TextEditingController();
  final shopName = TextEditingController();
  final description = TextEditingController();
  final openHours = TextEditingController();
  final area = TextEditingController();
  final city = TextEditingController();
  final pincode = TextEditingController();
  final whatsapp = TextEditingController();
  String? categoryId;
  String? state;
  bool whatsappSameAsMobile = true;

  ShopFormData();

  factory ShopFormData.fromAccount(ShopAccount a) {
    final d = ShopFormData()
      ..categoryId = a.categoryId
      ..state = a.state
      ..whatsappSameAsMobile = a.whatsapp == a.mobile;
    d.ownerName.text = a.ownerName;
    d.mobile.text = a.mobile;
    d.email.text = a.email;
    d.shopName.text = a.shopName;
    d.description.text = a.description;
    d.openHours.text = a.openHours;
    d.area.text = a.area;
    d.city.text = a.city;
    d.pincode.text = a.pincode;
    d.whatsapp.text = a.whatsapp;
    return d;
  }

  Category? get category {
    for (final c in CategoryCatalog.categories) {
      if (c.id == categoryId) return c;
    }
    return null;
  }

  String get whatsappNumber =>
      whatsappSameAsMobile ? mobile.text.trim() : whatsapp.text.trim();

  ShopAccount toAccount({
    required String id,
    required DateTime createdAt,
    ShopStatus? status,
  }) {
    return ShopAccount(
      id: id,
      ownerName: ownerName.text.trim(),
      mobile: mobile.text.trim(),
      email: email.text.trim(),
      shopName: shopName.text.trim(),
      categoryId: categoryId ?? '',
      categoryName: category?.name ?? '',
      description: description.text.trim(),
      openHours: openHours.text.trim(),
      area: area.text.trim(),
      city: city.text.trim(),
      state: state ?? '',
      pincode: pincode.text.trim(),
      whatsapp: whatsappNumber,
      status: status ?? ShopStatus.underReview,
      createdAt: createdAt,
    );
  }

  void dispose() {
    for (final c in [
      ownerName,
      mobile,
      email,
      shopName,
      description,
      openHours,
      area,
      city,
      pincode,
      whatsapp,
    ]) {
      c.dispose();
    }
  }
}

const _gap = SizedBox(height: AppSpacing.lg);
final _digitsOnly10 = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// Owner name, mobile and email.
class OwnerDetailsSection extends StatelessWidget {
  final ShopFormData data;

  /// Mobile is the account identity: editable at registration only.
  final bool mobileEditable;

  const OwnerDetailsSection({
    super.key,
    required this.data,
    this.mobileEditable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AppTextField(
          label: 'Owner name',
          hint: 'Full name as per ID',
          controller: data.ownerName,
          isRequired: true,
          validator: Validators.name,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          prefixIcon: Icons.person_outline_rounded,
        ),
        _gap,
        AppTextField(
          label: 'Mobile number',
          hint: '10-digit mobile number',
          controller: data.mobile,
          isRequired: true,
          enabled: mobileEditable,
          validator: Validators.mobile,
          keyboardType: TextInputType.phone,
          inputFormatters: _digitsOnly10,
          textInputAction: TextInputAction.next,
          prefixText: '+91  ',
        ),
        _gap,
        AppTextField(
          label: 'Email (optional)',
          hint: 'you@example.com',
          controller: data.email,
          validator: Validators.optionalEmail,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.mail_outline_rounded,
        ),
      ],
    );
  }
}

/// Shop name, category, description and opening hours.
class ShopDetailsSection extends StatelessWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  const ShopDetailsSection({
    super.key,
    required this.data,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Shop name',
          hint: 'e.g. Sharma General Store',
          controller: data.shopName,
          isRequired: true,
          validator: (v) => Validators.minLength(v, 3, field: 'Shop name'),
          textCapitalization: TextCapitalization.words,
          prefixIcon: Icons.storefront_outlined,
        ),
        _gap,
        FormField<String>(
          initialValue: data.categoryId,
          validator: (_) =>
              data.categoryId == null ? 'Select your shop category' : null,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  text: 'Shop category',
                  style: AppTextStyles.titleSmall.copyWith(fontSize: 13),
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in CategoryCatalog.categories)
                    _CategoryChoice(
                      category: c,
                      selected: data.categoryId == c.id,
                      onTap: () {
                        data.categoryId = c.id;
                        field.didChange(c.id);
                        onChanged();
                      },
                    ),
                ],
              ),
              if (field.hasError) ...[
                const SizedBox(height: 6),
                Text(
                  field.errorText!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ],
            ],
          ),
        ),
        _gap,
        AppTextField(
          label: 'About your shop',
          hint: 'What do you sell? Brands, specialities, services…',
          controller: data.description,
          isRequired: true,
          maxLines: 4,
          maxLength: 400,
          validator: (v) => Validators.minLength(v, 20, field: 'Description'),
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          label: 'Opening hours (optional)',
          hint: 'e.g. 10:00 AM - 9:00 PM',
          controller: data.openHours,
          prefixIcon: Icons.schedule_rounded,
        ),
      ],
    );
  }
}

class _CategoryChoice extends StatelessWidget {
  final Category category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChoice({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final visual = CategoryVisual.of(category.iconKey);
    return Material(
      color: selected ? visual.color.withValues(alpha: 0.1) : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.pillAll,
        side: BorderSide(
          color: selected ? visual.color : AppColors.border,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(visual.icon, size: 17, color: visual.color),
              const SizedBox(width: 6),
              Text(
                category.name,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Address + WhatsApp contact.
class ShopLocationSection extends StatelessWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  const ShopLocationSection({
    super.key,
    required this.data,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Shop address / area',
          hint: 'Shop no., street, locality',
          controller: data.area,
          isRequired: true,
          validator: (v) => Validators.minLength(v, 3, field: 'Address'),
          textCapitalization: TextCapitalization.words,
          prefixIcon: Icons.location_on_outlined,
        ),
        _gap,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppTextField(
                label: 'City',
                hint: 'e.g. Jaipur',
                controller: data.city,
                isRequired: true,
                validator: Validators.city,
                textCapitalization: TextCapitalization.words,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppTextField(
                label: 'PIN code',
                hint: '6 digits',
                controller: data.pincode,
                isRequired: true,
                validator: Validators.pincode,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
              ),
            ),
          ],
        ),
        _gap,
        Text.rich(
          TextSpan(
            text: 'State',
            style: AppTextStyles.titleSmall.copyWith(fontSize: 13),
            children: const [
              TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: data.state,
          isExpanded: true,
          style: AppTextStyles.bodyLarge,
          hint: const Text('Select state'),
          items: [
            for (final s in IndianStates.all)
              DropdownMenuItem(value: s, child: Text(s)),
          ],
          validator: (v) => v == null ? 'Select your state' : null,
          onChanged: (v) {
            data.state = v;
            onChanged();
          },
        ),
        _gap,
        Material(
          // Material (not a coloured Container) so the tile's ink ripple stays visible.
          color: AppColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.mdAll,
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            value: data.whatsappSameAsMobile,
            onChanged: (v) {
              data.whatsappSameAsMobile = v ?? true;
              onChanged();
            },
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: AppColors.primary,
            title: Text(
              'WhatsApp number is same as mobile',
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ),
        if (!data.whatsappSameAsMobile) ...[
          _gap,
          AppTextField(
            label: 'WhatsApp number',
            hint: '10-digit number',
            controller: data.whatsapp,
            isRequired: true,
            validator: Validators.mobile,
            keyboardType: TextInputType.phone,
            inputFormatters: _digitsOnly10,
            prefixText: '+91  ',
          ),
        ],
      ],
    );
  }
}
