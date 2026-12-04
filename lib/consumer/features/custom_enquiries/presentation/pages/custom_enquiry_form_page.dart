import 'dart:io';

import 'package:nukkad_mart/core/utils/media_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/categories/presentation/providers/category_providers.dart';
import 'package:nukkad_mart/consumer/features/custom_enquiries/presentation/providers/custom_enquiry_providers.dart';
import 'package:nukkad_mart/core/catalog/category.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/widgets/fallback_back.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';

/// Post a custom enquiry: pick a category (and subcategory), describe the
/// product, optionally attach a photo and / or a video.
class CustomEnquiryFormPage extends ConsumerStatefulWidget {
  const CustomEnquiryFormPage({super.key});

  @override
  ConsumerState<CustomEnquiryFormPage> createState() =>
      _CustomEnquiryFormPageState();
}

class _CustomEnquiryFormPageState extends ConsumerState<CustomEnquiryFormPage> {
  /// Client-side limits (the server has its own).
  static const maxVideoBytes = 100 * 1024 * 1024;
  static const maxImageBytes = 10 * 1024 * 1024;

  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  String? _categoryId;
  String? _subcategoryId;
  PickedMedia? _image;
  PickedMedia? _video;
  int _videoBytes = 0;
  String? _mediaError;
  bool _sending = false;
  double _progress = 0;
  CustomEnquiryResult? _sent;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  static String _mb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  Future<void> _pickImage() async {
    final file = await pickMedia(
      context,
      kind: MediaKind.image,
      title: 'Add a photo',
    );
    if (file == null) return;
    final bytes = file.bytes;
    if (!mounted) return;
    setState(() {
      if (bytes > maxImageBytes) {
        _mediaError =
            'Photo is ${_mb(bytes)}. Please choose one under ${_mb(maxImageBytes)}.';
      } else {
        _image = file;
        _mediaError = null;
      }
    });
  }

  Future<void> _pickVideo() async {
    final file = await pickMedia(
      context,
      kind: MediaKind.video,
      title: 'Add a video',
    );
    if (file == null) return;
    final bytes = file.bytes;
    if (!mounted) return;
    setState(() {
      if (bytes > maxVideoBytes) {
        _mediaError =
            'Video is ${_mb(bytes)}. Please choose one under ${_mb(maxVideoBytes)}.';
      } else {
        _video = file;
        _videoBytes = bytes;
        _mediaError = null;
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _sending = true;
      _progress = 0;
    });
    try {
      final result = await ref
          .read(myCustomEnquiriesProvider.notifier)
          .create(
            categoryId: _categoryId!,
            subcategoryId: _subcategoryId,
            message: _message.text,
            imagePath: _image?.path,
            videoPath: _video?.path,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (mounted) setState(() => _sent = result);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = _sent;
    if (sent != null) return _SuccessView(result: sent);

    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final category = categories.where((c) => c.id == _categoryId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: fallbackBackButton(context, AppRoutes.inquiries),
        title: const Text('New custom enquiry'),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screen),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: const BoxDecoration(
                      color: AppColors.infoSoft,
                      borderRadius: AppRadius.mdAll,
                    ),
                    child: Text(
                      'Tell us what you are looking for. Your request goes to the shops that sell in this category, and they will contact you.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.info,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Category *', style: AppTextStyles.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String>(
                    initialValue: _categoryId,
                    isExpanded: true,
                    hint: Text(
                      categories.isEmpty
                          ? 'Loading categories…'
                          : 'Select category',
                    ),
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    validator: (v) => v == null ? 'Select a category' : null,
                    onChanged: _sending
                        ? null
                        : (v) => setState(() {
                            _categoryId = v;
                            _subcategoryId = null;
                          }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Subcategory (optional)',
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(_categoryId),
                    initialValue: _subcategoryId,
                    isExpanded: true,
                    hint: Text(
                      category == null
                          ? 'Select a category first'
                          : 'Any subcategory',
                    ),
                    items: [
                      if (category != null) ...[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Any subcategory'),
                        ),
                        for (final s in category.subcategories)
                          DropdownMenuItem<String?>(
                            value: s.id,
                            child: Text(s.name),
                          ),
                      ],
                    ],
                    onChanged: _sending || category == null
                        ? null
                        : (v) => setState(() => _subcategoryId = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppTextField(
                    label: 'What do you need?',
                    hint:
                        'e.g. iPhone 15 Pro 256GB Natural Titanium, best price',
                    controller: _message,
                    isRequired: true,
                    enabled: !_sending,
                    maxLines: 4,
                    maxLength: 500,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v?.trim().length ?? 0) < 10
                        ? 'Please describe it in at least 10 characters'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Photo / video (optional)',
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'A picture or short video helps shops understand exactly what you want.',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _MediaButton(
                          icon: Icons.photo_outlined,
                          label: _image == null ? 'Add photo' : 'Change photo',
                          onTap: _sending ? null : _pickImage,
                          preview: _image == null
                              ? null
                              : Image.file(
                                  File(_image!.path),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                          onClear: _image == null || _sending
                              ? null
                              : () => setState(() => _image = null),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _MediaButton(
                          icon: Icons.videocam_outlined,
                          label: _video == null ? 'Add video' : 'Change video',
                          caption: _video == null
                              ? null
                              : '${_video!.name} · ${_mb(_videoBytes)}',
                          onTap: _sending ? null : _pickVideo,
                          onClear: _video == null || _sending
                              ? null
                              : () => setState(() => _video = null),
                        ),
                      ),
                    ],
                  ),
                  if (_mediaError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        _mediaError!,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.error,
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_sending && (_image != null || _video != null)) ...[
                        LinearProgressIndicator(
                          value: _progress >= 1 ? null : _progress,
                          borderRadius: AppRadius.pillAll,
                          minHeight: 6,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _progress >= 1
                              ? 'Sending to shops…'
                              : 'Uploading ${(_progress * 100).round()}%',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      PrimaryButton(
                        label: 'Send enquiry',
                        icon: Icons.send_rounded,
                        isLoading: _sending,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? caption;
  final Widget? preview;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  const _MediaButton({
    required this.icon,
    required this.label,
    this.caption,
    this.preview,
    this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Container(
            height: 110,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ?preview,
                Container(
                  color: preview == null ? null : const Color(0x66000000),
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 26,
                        color: preview == null
                            ? AppColors.primary
                            : Colors.white,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: AppTextStyles.titleSmall.copyWith(
                          color: preview == null
                              ? AppColors.textPrimary
                              : Colors.white,
                        ),
                      ),
                      if (caption != null)
                        Text(
                          caption!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onClear != null)
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: 'Remove',
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
              icon: const Icon(Icons.cancel_rounded, color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _SuccessView extends StatelessWidget {
  final CustomEnquiryResult result;

  const _SuccessView({required this.result});

  @override
  Widget build(BuildContext context) {
    final n = result.matchedShops;
    return Scaffold(
      appBar: AppBar(
        leading: fallbackBackButton(context, AppRoutes.inquiries),
        title: const Text('Custom enquiry'),
      ),
      body: Center(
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
                n > 0
                    ? 'Sent to $n matching ${n == 1 ? 'shop' : 'shops'}. They will contact you on your mobile number.'
                    : 'Your enquiry is posted. No shop sells in this category yet, but shops that join will see it.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                label: 'View my custom enquiries',
                // Back to the list underneath (it reloads itself); only when
                // there is none, open it from the Inquiries tab.
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.inquiries),
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: 'Back to home',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
