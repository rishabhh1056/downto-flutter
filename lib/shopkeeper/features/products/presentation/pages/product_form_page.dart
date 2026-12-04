import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/utils/media_picker.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/catalog/catalog_providers.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/products/domain/shop_product.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/providers/shop_product_providers.dart';

/// Add a new product, or edit one when [productId] is given.
class ProductFormPage extends ConsumerWidget {
  final String? productId;

  const ProductFormPage({super.key, this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEdit = productId != null;
    final products = ref.watch(shopProductsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit product' : 'Add product')),
      body: !isEdit
          ? _ProductForm(
              defaultCategoryId: ref.read(shopAccountProvider)?.categoryId,
            )
          : AsyncValueView<List<ShopProduct>>(
              value: products,
              onRetry: () => ref.invalidate(shopProductsProvider),
              data: (list) {
                final product = list
                    .where((p) => p.id == productId)
                    .firstOrNull;
                return product == null
                    ? const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'Product not found',
                        message: 'This product may have been deleted.',
                      )
                    : _ProductForm(product: product);
              },
            ),
    );
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  final ShopProduct? product;
  final String? defaultCategoryId;

  const _ProductForm({this.product, this.defaultCategoryId});

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _SpecRow {
  final label = TextEditingController();
  final value = TextEditingController();

  void dispose() {
    label.dispose();
    value.dispose();
  }
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _price = TextEditingController(text: _num(widget.product?.price));
  late final _mrp = TextEditingController(text: _num(widget.product?.mrp));
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late String? _categoryId =
      widget.product?.categoryId ?? widget.defaultCategoryId;
  late String? _subcategoryId = widget.product?.subcategoryId;
  late bool _active = widget.product?.isActive ?? true;
  final List<_SpecRow> _specs = [];
  PickedMedia? _selectedImage;
  bool _saving = false;

  static String? _num(double? v) =>
      v == null ? null : (v % 1 == 0 ? v.toInt().toString() : v.toString());

  @override
  void initState() {
    super.initState();
    for (final s
        in widget.product?.specifications ?? const <ShopProductSpec>[]) {
      _specs.add(
        _SpecRow()
          ..label.text = s.label
          ..value.text = s.value,
      );
    }
    if (_specs.isEmpty) _specs.add(_SpecRow());
  }

  @override
  void dispose() {
    for (final c in [_name, _price, _mrp, _description]) {
      c.dispose();
    }
    for (final s in _specs) {
      s.dispose();
    }
    super.dispose();
  }

  String? _validateMrp(String? v) {
    if (v == null || v.trim().isEmpty) return null; // optional
    final mrp = double.tryParse(v.trim());
    if (mrp == null || mrp <= 0) return 'Enter a valid MRP';
    final price = double.tryParse(_price.text.trim());
    if (price != null && mrp < price) return 'MRP can\'t be less than price';
    return null;
  }

  Future<void> _pickImage() async {
    // Camera or gallery.
    final image = await pickMedia(
      context,
      kind: MediaKind.image,
      title: 'Product photo',
    );
    if (image != null && mounted) setState(() => _selectedImage = image);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final existing = widget.product;
    // The shop's category is fixed (chosen at registration): the product goes
    // into it, with the subcategory picked here.
    final all = ref.read(catalogProvider).value ?? const <Category>[];
    final shop = ref.read(shopAccountProvider);
    final locked = findShopCategory(
      all,
      id: shop?.categoryId,
      name: shop?.categoryName,
    );
    final categoryId = locked?.id ?? _categoryId ?? shop?.categoryId ?? '';
    final legacySub = (locked?.subcategories ?? const <Subcategory>[])
        .where((s) => s.id == existing?.categoryId)
        .firstOrNull
        ?.id;
    final product = ShopProduct(
      id: existing?.id ?? 'sp_${DateTime.now().millisecondsSinceEpoch}',
      name: _name.text.trim(),
      categoryId: categoryId,
      subcategoryId: _subcategoryId ?? legacySub,
      price: double.parse(_price.text.trim()),
      mrp: _mrp.text.trim().isEmpty ? null : double.parse(_mrp.text.trim()),
      description: _description.text.trim(),
      specifications: [
        for (final s in _specs)
          if (s.label.text.trim().isNotEmpty && s.value.text.trim().isNotEmpty)
            ShopProductSpec(s.label.text.trim(), s.value.text.trim()),
      ],
      imageUrls: existing?.imageUrls ?? const [],
      isActive: _active,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    setState(() => _saving = true);
    try {
      await ref
          .read(shopProductsProvider.notifier)
          .save(product, imagePath: _selectedImage?.path);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(existing == null ? 'Product added' : 'Product updated'),
        ),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Exception: ', '').trim().isEmpty
                  ? 'Could not save. Try again.'
                  : e.toString().replaceFirst('Exception: ', ''),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Categories + subcategories come from the API.
    final catalog = ref.watch(catalogProvider);
    final all = catalog.value ?? const <Category>[];
    final shop = ref.watch(shopAccountProvider);

    // The shop chose its category ONCE at registration: products are added
    // inside it, so only a subcategory is picked here. If the shop's category
    // cannot be matched (older accounts) the full category list is offered.
    final locked = findShopCategory(
      all,
      id: shop?.categoryId,
      name: shop?.categoryName,
    );
    final category =
        locked ?? all.where((c) => c.id == _categoryId).firstOrNull;
    final subcategoryOptions = <String, Subcategory>{
      for (final s in category?.subcategories ?? const <Subcategory>[])
        if (s.id.isNotEmpty) s.id: s,
    }.values.toList();
    // Older products stored the subcategory in `category`.
    final currentSub = subcategoryOptions
        .where(
          (s) => s.id == _subcategoryId || s.id == widget.product?.categoryId,
        )
        .firstOrNull
        ?.id;
    const gap = SizedBox(height: AppSpacing.lg);

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                _PhotosSection(
                  images: widget.product?.imageUrls ?? const [],
                  selectedImage: _selectedImage,
                  onPick: _pickImage,
                  onRemove: () => setState(() => _selectedImage = null),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Product name',
                  hint: 'e.g. Cotton Kurta, Size M-XXL',
                  controller: _name,
                  isRequired: true,
                  validator: (v) =>
                      Validators.minLength(v, 3, field: 'Product name'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                gap,
                _label('Category', required: true),
                if (catalog.isLoading && all.isEmpty)
                  const Shimmer(
                    child: SkeletonBox(
                      width: double.infinity,
                      height: 52,
                      radius: 12,
                    ),
                  )
                else if (locked != null)
                  _LockedCategoryField(name: locked.name)
                else
                  DropdownButtonFormField<String>(
                    initialValue: all.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    isExpanded: true,
                    style: AppTextStyles.bodyLarge,
                    hint: Text(
                      catalog.hasError
                          ? 'Could not load categories'
                          : 'Select category',
                    ),
                    items: [
                      for (final c in all)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    validator: (v) => v == null ? 'Select a category' : null,
                    onChanged: (v) => setState(() {
                      _categoryId = v;
                      _subcategoryId = null;
                    }),
                  ),
                if (catalog.hasError && all.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => ref.invalidate(catalogProvider),
                      child: const Text('Retry'),
                    ),
                  ),
                if (category != null && subcategoryOptions.isNotEmpty) ...[
                  gap,
                  _label('Subcategory', required: true),
                  DropdownButtonFormField<String>(
                    key: ValueKey('${category.id}-$currentSub'),
                    initialValue: currentSub,
                    isExpanded: true,
                    style: AppTextStyles.bodyLarge,
                    hint: Text('Select a subcategory of ${category.name}'),
                    items: [
                      for (final s in subcategoryOptions)
                        DropdownMenuItem(value: s.id, child: Text(s.name)),
                    ],
                    validator: (v) => v == null ? 'Select a subcategory' : null,
                    onChanged: (v) => setState(() => _subcategoryId = v),
                  ),
                ],
                gap,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Selling price',
                        hint: '0',
                        controller: _price,
                        isRequired: true,
                        prefixText: '₹ ',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        validator: (v) => Validators.amount(v),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppTextField(
                        label: 'MRP (optional)',
                        hint: '0',
                        controller: _mrp,
                        prefixText: '₹ ',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        validator: _validateMrp,
                      ),
                    ),
                  ],
                ),
                gap,
                AppTextField(
                  label: 'Description',
                  hint:
                      'Material, sizes, colours, warranty, what makes it special…',
                  controller: _description,
                  isRequired: true,
                  maxLines: 4,
                  maxLength: 600,
                  validator: (v) =>
                      Validators.minLength(v, 15, field: 'Description'),
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpacing.sm),
                _SpecsEditor(
                  rows: _specs,
                  onAdd: () => setState(() => _specs.add(_SpecRow())),
                  onRemove: (i) => setState(() => _specs.removeAt(i).dispose()),
                ),
                gap,
                Material(
                  // Material (not a coloured Container) so the tile's ink ripple stays visible.
                  color: AppColors.surface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                    side: BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile(
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.success,
                    title: const Text(
                      'Show to customers',
                      style: AppTextStyles.titleSmall,
                    ),
                    subtitle: Text(
                      _active
                          ? 'Product is live in your shop'
                          : 'Product is hidden from customers',
                      style: AppTextStyles.bodySmall,
                    ),
                  ),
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
                  label: widget.product == null
                      ? 'Add product'
                      : 'Save changes',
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

  Widget _label(String text, {bool required = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text.rich(
      TextSpan(
        text: text,
        style: AppTextStyles.titleSmall.copyWith(fontSize: 13),
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
        ],
      ),
    ),
  );
}

/// Photos: existing images are shown; uploading needs the backend / storage,
/// so the add tile explains that instead of pretending to upload.
class _PhotosSection extends StatelessWidget {
  final List<String> images;
  final PickedMedia? selectedImage;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _PhotosSection({
    required this.images,
    required this.selectedImage,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Photos', style: AppTextStyles.titleSmall.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        SizedBox(
          height: 92,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final url in images) ...[
                AppNetworkImage(
                  url: url,
                  width: 92,
                  height: 92,
                  borderRadius: AppRadius.mdAll,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              // The photo just picked: shown right away (uploaded on save).
              if (selectedImage != null) ...[
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.mdAll,
                      child: Image.file(
                        File(selectedImage!.path),
                        width: 92,
                        height: 92,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(
                          width: 92,
                          height: 92,
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: onRemove,
                        child: const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.black54,
                          child: Icon(
                            Icons.close_rounded,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              InkWell(
                borderRadius: AppRadius.mdAll,
                onTap: onPick,
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: AppRadius.mdAll,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedImage == null && images.isEmpty
                            ? 'Add photo'
                            : 'Change photo',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpecsEditor extends StatelessWidget {
  final List<_SpecRow> rows;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _SpecsEditor({
    required this.rows,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Specifications (optional)',
                style: AppTextStyles.titleSmall.copyWith(fontSize: 13),
              ),
            ),
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        for (var i = 0; i < rows.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: rows[i].label,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Material',
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: rows[i].value,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Pure cotton',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: rows.length == 1 ? null : () => onRemove(i),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The shop's category, shown read-only in the product form: it was chosen
/// once at registration, so products are only ever added inside it.
class _LockedCategoryField extends StatelessWidget {
  final String name;

  const _LockedCategoryField({required this.name});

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
        Expanded(child: Text(name, style: AppTextStyles.bodyLarge)),
        Text('Your shop category', style: AppTextStyles.bodySmall),
      ],
    ),
  );
}
