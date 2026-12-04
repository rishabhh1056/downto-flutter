import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/location/geocode.dart';
import 'package:nukkad_mart/core/location/location_permission.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/utils/media_picker.dart';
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
  final panNumber = TextEditingController();
  final epicNumber = TextEditingController();
  final website = TextEditingController();
  final instagram = TextEditingController();
  PickedMedia? aadharCard;
  PickedMedia? panCard;

  /// Shop logo picked now (uploaded as `image`) and the one already saved.
  PickedMedia? logo;
  String logoUrl = '';

  /// Shop banners (each uploaded as a `detailimage` part): new picks, and the
  /// ones already saved on the server.
  final List<PickedMedia> banners = [];
  List<String> bannerUrls = [];

  /// Saved banners the shopkeeper removed in this form (deleted on save).
  final List<String> removedBannerUrls = [];

  /// Shop colour `#RRGGBB`, one of [ShopTheme.palette] (soft tones only).
  String colorHex = ShopTheme.defaultHex;
  String? categoryId;
  String? state;

  /// Shop position for customers' directions (pinned with the current
  /// location, or found from the address when left empty).
  double? latitude;
  double? longitude;
  bool whatsappSameAsMobile = true;

  ShopFormData();

  factory ShopFormData.fromAccount(ShopAccount a) {
    final d = ShopFormData()
      ..categoryId = a.categoryId
      ..categoryName = a.categoryName
      ..state = a.state
      ..latitude = a.latitude
      ..longitude = a.longitude
      ..logoUrl = a.logoUrl
      ..bannerUrls = [
        ...a.bannerUrls.isNotEmpty
            ? a.bannerUrls
            : [if (a.bannerUrl.isNotEmpty) a.bannerUrl],
      ]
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
    d.panNumber.text = a.panNumber;
    d.epicNumber.text = a.epicNumber;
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
      panNumber: panNumber.text.trim().toUpperCase(),
      epicNumber: epicNumber.text.trim().toUpperCase(),
      latitude: latitude,
      longitude: longitude,
      colorHex: colorHex,
      logoUrl: logoUrl,
      bannerUrl: bannerUrls.firstOrNull ?? '',
      bannerUrls: bannerUrls,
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
      panNumber,
      epicNumber,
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

  Future<void> _pickLogo(BuildContext context) async {
    final file = await pickMedia(
      context,
      kind: MediaKind.image,
      title: 'Shop logo',
    );
    if (file != null) {
      data.logo = file;
      onChanged();
    }
  }

  Future<void> _addBanner(BuildContext context) async {
    final file = await pickMedia(
      context,
      kind: MediaKind.image,
      title: 'Add a shop banner',
    );
    if (file != null) {
      data.banners.add(file);
      onChanged();
    }
  }

  /// Banners as a strip: the shop's saved banners, the new ones (removable)
  /// and an "Add" tile. The first one is the cover customers see on cards.
  Widget _bannerStrip(BuildContext context) {
    // With a one-banner limit a new pick replaces the saved one.
    final showSaved = kMaxShopBanners > 1 || data.banners.isEmpty;
    return SizedBox(
      height: 110,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (showSaved)
            for (final url in data.bannerUrls)
              _BannerThumb(
                // A saved banner: removed from the shop when the form is saved.
                onRemove: () {
                  data.bannerUrls.remove(url);
                  data.removedBannerUrls.add(url);
                  onChanged();
                },
                child: AppNetworkImage(url: url),
              ),
          for (var i = 0; i < data.banners.length; i++)
            _BannerThumb(
              onRemove: () {
                data.banners.removeAt(i);
                onChanged();
              },
              child: Image.file(
                File(data.banners[i].path),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          if ((showSaved ? data.bannerUrls.length : 0) + data.banners.length <
              kMaxShopBanners)
            InkWell(
              onTap: () => _addBanner(context),
              borderRadius: AppRadius.mdAll,
              child: Container(
                width: 150,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.primary,
                      size: 30,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      data.bannerUrls.isEmpty ? 'Add banner' : 'Change banner',
                    ),
                  ],
                ),
              ),
            ),
        ],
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
              onPressed: () => _pickLogo(context),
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
        Text('Shop banner images (optional)', style: AppTextStyles.titleSmall),
        const SizedBox(height: 2),
        Text(
          kMaxShopBanners > 1
              ? 'Add up to $kMaxShopBanners wide photos of your shop. Customers swipe through them at the top of your shop page.'
              : 'A wide photo of your shop, shown at the top of your shop page.',
          style: AppTextStyles.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        _bannerStrip(context),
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
  final PickedMedia? file;
  final ValueChanged<PickedMedia?> onPick;

  const _DocumentPicker({
    required this.label,
    required this.file,
    required this.onPick,
  });

  Future<void> _pick(BuildContext context) async {
    final file = await pickMedia(
      context,
      kind: MediaKind.document,
      title: label,
    );
    if (file != null) {
      onPick(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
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
        _PinLocationCard(data: data, onChanged: onChanged),
        _gap,
        if (!showDocuments)
          // Edit shop: identity details are fixed once registered.
          _LockedInfo(
            title: 'Business / identity details',
            rows: [
              ('GST number', data.gstNumber.text.trim()),
              if (data.panNumber.text.trim().isNotEmpty)
                ('PAN number', data.panNumber.text.trim()),
              if (data.epicNumber.text.trim().isNotEmpty)
                ('Voter ID (EPIC)', data.epicNumber.text.trim()),
              ('Aadhaar / PAN documents', 'Uploaded'),
            ],
          )
        else ...[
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
          AppTextField(
            label: 'PAN number (optional)',
            hint: 'e.g. ABCDE1234F',
            controller: data.panNumber,
            validator: (v) {
              final value = v?.trim().toUpperCase() ?? '';
              if (value.isEmpty) return null;
              return RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(value)
                  ? null
                  : 'Enter a valid PAN number';
            },
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(10)],
          ),
          _gap,
          AppTextField(
            label: 'Voter ID / EPIC number (optional)',
            hint: 'e.g. ABC1234567',
            controller: data.epicNumber,
            validator: (v) {
              final value = v?.trim().toUpperCase() ?? '';
              if (value.isEmpty) return null;
              return RegExp(r'^[A-Z]{3}[0-9]{7}$').hasMatch(value)
                  ? null
                  : 'Enter a valid EPIC number (3 letters + 7 digits)';
            },
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(10)],
          ),
          const SizedBox(height: 4),
          Text(
            'PAN and Voter ID are optional: you can give either one, or skip both.',
            style: AppTextStyles.bodySmall,
          ),
          _gap,
        ],
        if (showDocuments) ...[
          FormField<PickedMedia>(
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
          FormField<PickedMedia>(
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

/// Read-only details (the shop cannot change them after registration).
class _LockedInfo extends StatelessWidget {
  final String title;
  final List<(String, String)> rows;

  const _LockedInfo({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 17,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(title, style: AppTextStyles.titleSmall)),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'These cannot be changed after registration.',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
                  Text(
                    value.isEmpty ? '-' : value,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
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

/// One banner in the strip; [onRemove] shows a ✕ (only for new, unsaved ones).
class _BannerThumb extends StatelessWidget {
  final Widget child;
  final VoidCallback? onRemove;

  const _BannerThumb({required this.child, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Stack(
        children: [
          Container(
            width: 170,
            height: 110,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: child,
          ),
          if (onRemove != null)
            Positioned(
              top: 2,
              right: 2,
              child: IconButton.filled(
                tooltip: 'Remove',
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                onPressed: onRemove,
                icon: const Icon(Icons.close_rounded, size: 16),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Shop location": pins the shop on the map with the phone's current
/// position, so customers get exact directions. Handles every permission
/// state (allow / blocked / location switched off) with a clear next step.
class _PinLocationCard extends ConsumerStatefulWidget {
  final ShopFormData data;
  final VoidCallback onChanged;

  const _PinLocationCard({required this.data, required this.onChanged});

  @override
  ConsumerState<_PinLocationCard> createState() => _PinLocationCardState();
}

class _PinLocationCardState extends ConsumerState<_PinLocationCard> {
  bool _busy = false;
  String? _message;
  LocationStatus? _problem;

  Future<void> _pin() async {
    final service = ref.read(locationServiceProvider);
    setState(() {
      _busy = true;
      _message = null;
      _problem = null;
    });
    try {
      final status = await service.request();
      if (status == LocationStatus.granted ||
          status == LocationStatus.unknown) {
        final point = await service.currentPoint();
        if (point != null) {
          widget.data.latitude = point.lat;
          widget.data.longitude = point.lng;
          widget.onChanged();
        } else {
          _message =
              'Could not get your location. Go outside or near a window and try again.';
        }
      } else {
        _problem = status;
        _message = switch (status) {
          LocationStatus.deniedForever =>
            'Location is blocked for this app. Open the settings and allow it.',
          LocationStatus.serviceOff =>
            'Your phone\'s location is off. Turn it on and try again.',
          _ => 'Location permission is needed to pin your shop.',
        };
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    final isSet = d.latitude != null && d.longitude != null;
    final service = ref.read(locationServiceProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isSet ? AppColors.successSoft : AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: isSet ? AppColors.success : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isSet ? Icons.check_circle_rounded : Icons.my_location_rounded,
                color: isSet ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isSet ? 'Shop location saved' : 'Pin your shop location',
                  style: AppTextStyles.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isSet
                ? '${d.latitude!.toStringAsFixed(5)}, ${d.longitude!.toStringAsFixed(5)}'
                : 'Stand at your shop and tap the button, so customers get '
                      'exact directions. If you skip it, we find your shop '
                      'from the address.',
            style: AppTextStyles.bodySmall,
          ),
          if (_message != null) ...[
            const SizedBox(height: 6),
            Text(
              _message!,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _pin,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location_rounded, size: 18),
                label: Text(
                  isSet
                      ? 'Update to current location'
                      : 'Use my current location',
                ),
              ),
              if (_problem == LocationStatus.deniedForever)
                TextButton(
                  onPressed: service.openAppSettings,
                  child: const Text('Open settings'),
                ),
              if (_problem == LocationStatus.serviceOff)
                TextButton(
                  onPressed: service.openLocationSettings,
                  child: const Text('Turn on location'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

extension ShopFormLocation on ShopFormData {
  /// Fills the shop position from the typed address when it was not pinned
  /// (best effort: stays empty if the address cannot be found).
  Future<void> ensurePosition() async {
    if (latitude != null && longitude != null) return;
    final point = await geocodeAddress(
      [
        area.text.trim(),
        city.text.trim(),
        [state ?? '', pincode.text.trim()].where((e) => e.isNotEmpty).join(' '),
        'India',
      ].where((e) => e.isNotEmpty).join(', '),
    );
    if (point != null) {
      latitude = point.lat;
      longitude = point.lng;
    }
  }
}
