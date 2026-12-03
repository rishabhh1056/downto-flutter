import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:file_picker/file_picker.dart';
import 'package:nukkad_mart/core/constants/indian_states.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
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
  final gstNumber = TextEditingController();
  final website = TextEditingController();
  final instagram = TextEditingController();
  PlatformFile? aadharCard;
  PlatformFile? panCard;

  /// Shop logo picked now (uploaded as `image`) and the one already saved.
  PlatformFile? logo;
  String logoUrl = '';

  /// Shop banner image (uploaded as `detailimage`) picked now / already saved.
  PlatformFile? banner;
  String bannerUrl = '';

  /// Shop colour `#RRGGBB`, one of [ShopTheme.palette] (soft tones only).
  String colorHex = ShopTheme.defaultHex;
  String? categoryId;
  String? state;
  bool whatsappSameAsMobile = true;

  ShopFormData();

  factory ShopFormData.fromAccount(ShopAccount a) {
    final d = ShopFormData()
      ..categoryId = a.categoryId
      ..categoryName = a.categoryName
      ..state = a.state
      ..logoUrl = a.logoUrl
      ..bannerUrl = a.bannerUrl
      ..colorHex = ShopTheme.normalize(a.colorHex) ?? ShopTheme.defaultHex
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
    d.gstNumber.text = a.gstNumber;
    d.website.text = a.website;
    d.instagram.text = a.instagram;
    return d;
  }

  /// Name of the chosen category (sent to the server, shown on the profile).
  String categoryName = '';

  String get whatsappNumber =>
      whatsappSameAsMobile ? mobile.text.trim() : whatsapp.text.trim();

  bool get hasRequiredDocuments =>
      aadharCard?.path != null && panCard?.path != null;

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
      categoryName: categoryName,
      description: description.text.trim(),
      openHours: openHours.text.trim(),
      area: area.text.trim(),
      city: city.text.trim(),
      state: state ?? '',
      pincode: pincode.text.trim(),
      whatsapp: whatsappNumber,
      gstNumber: gstNumber.text.trim(),
      colorHex: colorHex,
      logoUrl: logoUrl,
      bannerUrl: bannerUrl,
      website: website.text.trim(),
      instagram: instagram.text.trim(),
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
      gstNumber,
      website,
      instagram,
    ]) {
      c.dispose();
    }
  }
}

const _gap = SizedBox(height: AppSpacing.lg);

/// Optional website: empty is fine, otherwise it must look like a web address.
String? _optionalWebsite(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return null;
  final uri = Uri.tryParse(value.startsWith('http') ? value : 'https://$value');
  final ok = uri != null && uri.host.contains('.') && !uri.host.contains(' ');
  return ok ? null : 'Enter a valid website link';
}

/// Optional Instagram: a link or a @handle.
String? _optionalInstagram(String? v) {
  final value = v?.trim() ?? '';
  if (value.isEmpty) return null;
  if (RegExp(r'^@?[A-Za-z0-9._]{1,30}$').hasMatch(value)) return null;
  return _optionalWebsite(value) == null && value.contains('instagram.com')
      ? null
      : 'Enter your Instagram link or @handle';
}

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
class ShopDetailsSection extends ConsumerWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  /// The category is chosen ONCE, at registration; later the shop only picks
  /// subcategories (in the product form). So it is read-only when editing.
  final bool categoryEditable;

  const ShopDetailsSection({
    super.key,
    required this.data,
    required this.onChanged,
    this.categoryEditable = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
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
              if (!categoryEditable)
                _LockedCategory(name: data.categoryName)
              else
                catalog.when(
                  skipLoadingOnReload: true,
                  loading: () => const Shimmer(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        SkeletonBox(width: 110, height: 36, radius: 18),
                        SkeletonBox(width: 90, height: 36, radius: 18),
                        SkeletonBox(width: 130, height: 36, radius: 18),
                      ],
                    ),
                  ),
                  error: (e, _) => Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.toString(),
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.invalidate(catalogProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                  data: (categories) => Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final c in categories)
                        _CategoryChoice(
                          category: c,
                          selected: data.categoryId == c.id,
                          onTap: () {
                            data.categoryId = c.id;
                            data.categoryName = c.name;
                            field.didChange(c.id);
                            onChanged();
                          },
                        ),
                    ],
                  ),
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
        _gap,
        ShopBrandingSection(data: data, onChanged: onChanged),
      ],
    );
  }
}

/// Shop logo + shop colour. The colour is picked from a fixed palette of soft
/// tones, so the shop card background and the shop page theme always look
/// good (no dark colours can be chosen).
class ShopBrandingSection extends StatelessWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  const ShopBrandingSection({
    super.key,
    required this.data,
    required this.onChanged,
  });

  Future<void> _pickLogo() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (file != null) {
      data.logo = file;
      onChanged();
    }
  }

  Future<void> _pickBanner() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    if (file != null) {
      data.banner = file;
      onChanged();
    }
  }

  /// Wide preview of the shop banner (shown on the shop page).
  Widget _bannerPreview() {
    final path = data.banner?.path;
    Widget child;
    if (path != null) {
      child = Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } else if (data.bannerUrl.isNotEmpty) {
      child = AppNetworkImage(url: data.bannerUrl);
    } else {
      child = const Center(
        child: Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.textMuted,
          size: 32,
        ),
      );
    }
    return InkWell(
      onTap: _pickBanner,
      borderRadius: AppRadius.mdAll,
      child: Container(
        height: 120,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.border),
        ),
        child: child,
      ),
    );
  }

  Widget _logoPreview(ShopTheme? theme) {
    const size = 72.0;
    final path = data.logo?.path;
    if (path != null) {
      return ClipOval(
        child: Image.file(
          File(path),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const SizedBox(width: size, height: size),
        ),
      );
    }
    return InitialsAvatar(
      name: data.shopName.text.isEmpty ? 'Shop' : data.shopName.text,
      imageUrl: data.logoUrl,
      tint: theme?.accent,
      size: size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.fromHex(data.colorHex);
    final shopName = data.shopName.text.trim().isEmpty
        ? 'Your shop name'
        : data.shopName.text.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Shop logo (optional)', style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _logoPreview(theme),
            const SizedBox(width: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: _pickLogo,
              icon: const Icon(Icons.image_outlined),
              label: Text(
                data.logo != null || data.logoUrl.isNotEmpty
                    ? 'Change logo'
                    : 'Upload logo',
              ),
            ),
          ],
        ),
        _gap,
        Text('Shop banner image (optional)', style: AppTextStyles.titleSmall),
        const SizedBox(height: 2),
        Text(
          'Wide photo of your shop, shown at the top of your shop page.',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        _bannerPreview(),
        _gap,
        Text('Shop colour', style: AppTextStyles.titleSmall),
        const SizedBox(height: 2),
        Text(
          'Used for your shop card and shop page. Only soft, readable colours are offered.',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final option in ShopTheme.palette)
              _Swatch(
                option: option,
                selected: ShopTheme.normalize(data.colorHex) == option.hex,
                onTap: () {
                  data.colorHex = option.hex;
                  onChanged();
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        // Live preview of the shop card.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme?.background ?? AppColors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: theme?.border ?? AppColors.border),
          ),
          child: Row(
            children: [
              InitialsAvatar(
                name: shopName,
                imageUrl: data.logoUrl,
                tint: theme?.accent,
                size: 44,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shopName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.titleSmall,
                    ),
                    Text(
                      'Preview of your shop card',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final ShopThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = ShopTheme.fromHex(option.hex)!;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.name} colour',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: option.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? AppColors.textPrimary : Colors.transparent,
              width: 2.5,
            ),
          ),
          child: selected
              ? Icon(Icons.check_rounded, color: theme.onAccent, size: 22)
              : null,
        ),
      ),
    );
  }
}

/// The shop's category when it can no longer be changed.
class _LockedCategory extends StatelessWidget {
  final String name;

  const _LockedCategory({required this.name});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surfaceMuted,
      borderRadius: AppRadius.mdAll,
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.lock_outline_rounded,
          size: 18,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            name.isEmpty ? 'Not set' : name,
            style: AppTextStyles.titleSmall,
          ),
        ),
        Text('Cannot be changed', style: AppTextStyles.bodySmall),
      ],
    ),
  );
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
class _DocumentPicker extends StatelessWidget {
  final String label;
  final PlatformFile? file;
  final ValueChanged<PlatformFile?> onPick;

  const _DocumentPicker({
    required this.label,
    required this.file,
    required this.onPick,
  });

  Future<void> _pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (file != null) {
      onPick(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _pick,
      borderRadius: AppRadius.mdAll,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.upload_file_rounded, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.titleSmall),
                  Text(
                    file?.name ?? 'Upload PDF, JPG or PNG',
                    style: AppTextStyles.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class ShopLocationSection extends StatelessWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  /// Aadhaar / PAN uploads: registration only (they cannot be edited later).
  final bool showDocuments;

  const ShopLocationSection({
    super.key,
    required this.data,
    required this.onChanged,
    this.showDocuments = true,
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
        AppTextField(
          label: 'GST number',
          hint: 'e.g. 07AAAAA0000A1Z5',
          controller: data.gstNumber,
          isRequired: true,
          validator: (v) {
            final value = v?.trim().toUpperCase() ?? '';
            if (value.isEmpty) return 'Enter your GST number';
            if (!RegExp(
              r'^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
            ).hasMatch(value)) {
              return 'Enter a valid GST number';
            }
            return null;
          },
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(15)],
        ),
        _gap,
        if (showDocuments) ...[
          FormField<PlatformFile>(
            initialValue: data.aadharCard,
            validator: (_) =>
                data.aadharCard == null ? 'Upload your Aadhaar card' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DocumentPicker(
                  label: 'Aadhaar card',
                  file: data.aadharCard,
                  onPick: (file) {
                    data.aadharCard = file;
                    field.didChange(file);
                    onChanged();
                  },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      field.errorText!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _gap,
          FormField<PlatformFile>(
            initialValue: data.panCard,
            validator: (_) =>
                data.panCard == null ? 'Upload your PAN card' : null,
            builder: (field) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DocumentPicker(
                  label: 'PAN card',
                  file: data.panCard,
                  onPick: (file) {
                    data.panCard = file;
                    field.didChange(file);
                    onChanged();
                  },
                ),
                if (field.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      field.errorText!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _gap,
        ],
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
        _gap,
        AppTextField(
          label: 'Website (optional)',
          hint: 'https://yourshop.com',
          controller: data.website,
          keyboardType: TextInputType.url,
          validator: _optionalWebsite,
          prefixIcon: Icons.language_rounded,
        ),
        _gap,
        AppTextField(
          label: 'Instagram (optional)',
          hint: 'https://instagram.com/yourshop',
          controller: data.instagram,
          keyboardType: TextInputType.url,
          validator: _optionalInstagram,
          prefixIcon: Icons.camera_alt_outlined,
        ),
      ],
    );
  }
}
