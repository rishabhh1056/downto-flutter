import 'package:nukkad_mart/core/utils/media_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/shopkeeper/features/products/presentation/providers/shop_product_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/reels/presentation/providers/shop_reel_providers.dart';

/// Upload a reel: pick a video, add a caption, optionally link a product.
class ReelUploadPage extends ConsumerStatefulWidget {
  const ReelUploadPage({super.key});

  @override
  ConsumerState<ReelUploadPage> createState() => _ReelUploadPageState();
}

class _ReelUploadPageState extends ConsumerState<ReelUploadPage> {
  /// Client-side size limit (a typical short reel is far below this).
  static const maxBytes = 100 * 1024 * 1024;

  final _caption = TextEditingController();
  PickedMedia? _video;
  int _videoBytes = 0;
  String? _videoError;
  String? _productId;
  bool _uploading = false;
  double _progress = 0;

  @override
  void dispose() {
    _caption.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    final file = await pickMedia(
      context,
      kind: MediaKind.video,
      title: 'Add your reel',
    );
    if (file == null) return;
    final bytes = file.bytes;
    if (!mounted) return;
    setState(() {
      _video = file;
      _videoBytes = bytes;
      _videoError = bytes > maxBytes
          ? 'This video is ${_mb(bytes)}. Please choose one under ${_mb(maxBytes)}.'
          : null;
    });
  }

  static String _mb(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';

  Future<void> _upload() async {
    final path = _video?.path;
    if (path == null) {
      setState(() => _videoError = 'Choose a video first');
      return;
    }
    if (_videoError != null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _uploading = true;
      _progress = 0;
    });
    try {
      await ref
          .read(shopReelsProvider.notifier)
          .upload(
            videoPath: path,
            caption: _caption.text,
            productId: _productId,
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reel uploaded')));
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(shopProductsProvider).value ?? const [];
    final video = _video;

    return Scaffold(
      appBar: AppBar(title: const Text('Upload reel')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              children: [
                Text('Video', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                InkWell(
                  onTap: _uploading ? null : _pickVideo,
                  borderRadius: AppRadius.lgAll,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: AppRadius.lgAll,
                      border: Border.all(
                        color: _videoError == null
                            ? AppColors.border
                            : AppColors.error,
                      ),
                    ),
                    child: video == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.video_library_outlined,
                                size: 36,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Tap to choose a video',
                                style: AppTextStyles.titleSmall,
                              ),
                              Text(
                                'Vertical video, up to ${_mb(maxBytes)}',
                                style: AppTextStyles.bodySmall,
                              ),
                            ],
                          )
                        : Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.movie_outlined,
                                  size: 40,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        video.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.titleSmall,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _mb(_videoBytes),
                                        style: AppTextStyles.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.swap_horiz_rounded,
                                  color: AppColors.textMuted,
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
                if (_videoError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _videoError!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Caption (optional)',
                  hint: 'e.g. New stock of iPhone 15 Pro!',
                  controller: _caption,
                  enabled: !_uploading,
                  maxLines: 3,
                  maxLength: 150,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Product (optional)', style: AppTextStyles.titleSmall),
                const SizedBox(height: 2),
                Text(
                  'Link a product so customers can open it from the reel.',
                  style: AppTextStyles.bodySmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String?>(
                  initialValue: _productId,
                  isExpanded: true,
                  hint: const Text('No product'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('No product'),
                    ),
                    for (final p in products)
                      DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text(p.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: _uploading
                      ? null
                      : (v) => setState(() => _productId = v),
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
                    if (_uploading) ...[
                      LinearProgressIndicator(
                        value: _progress >= 1 ? null : _progress,
                        borderRadius: AppRadius.pillAll,
                        minHeight: 6,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _progress >= 1
                            ? 'Processing your video…'
                            : 'Uploading ${(_progress * 100).round()}%',
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    PrimaryButton(
                      label: 'Upload reel',
                      icon: Icons.cloud_upload_outlined,
                      isLoading: _uploading,
                      onPressed: _upload,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
