import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// What the user is asked to provide.
enum MediaKind {
  /// A photo: take one with the camera or pick it from the gallery.
  image,

  /// A video: record one or pick it from the gallery.
  video,

  /// A document: photo with the camera / gallery, or a PDF / image file.
  document,
}

/// A file chosen by the user (camera, gallery or file picker).
class PickedMedia {
  final String path;
  final String name;
  final int bytes;

  const PickedMedia({
    required this.path,
    required this.name,
    required this.bytes,
  });
}

enum _Source { camera, gallery, files }

/// Asks "Camera or Gallery?" (documents also offer "Files") in a bottom sheet,
/// then opens the chosen source. Returns null when the user cancels or the
/// source cannot be opened (a short message is shown in that case).
Future<PickedMedia?> pickMedia(
  BuildContext context, {
  required MediaKind kind,
  String? title,
}) async {
  final source = await showModalBottomSheet<_Source>(
    context: context,
    showDragHandle: true,
    builder: (_) => _SourceSheet(kind: kind, title: title),
  );
  if (source == null || !context.mounted) return null;

  try {
    switch (source) {
      case _Source.files:
        final file = await FilePicker.pickFile(
          type: FileType.custom,
          allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
        );
        final path = file?.path;
        if (file == null || path == null) return null;
        return PickedMedia(
          path: path,
          name: file.name,
          bytes: await file.length() ?? 0,
        );
      case _Source.camera || _Source.gallery:
        final from = source == _Source.camera
            ? ImageSource.camera
            : ImageSource.gallery;
        final picker = ImagePicker();
        final XFile? picked = kind == MediaKind.video
            ? await picker.pickVideo(
                source: from,
                maxDuration: const Duration(minutes: 2),
              )
            : await picker.pickImage(
                source: from,
                imageQuality: 85,
                maxWidth: 1920,
              );
        if (picked == null) return null;
        return PickedMedia(
          path: picked.path,
          name: picked.name,
          bytes: await File(picked.path).length(),
        );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              source == _Source.camera
                  ? 'Could not open the camera. Allow camera access in Settings, or use the gallery.'
                  : 'Could not open your files. Please try again.',
            ),
          ),
        );
    }
    return null;
  }
}

class _SourceSheet extends StatelessWidget {
  final MediaKind kind;
  final String? title;

  const _SourceSheet({required this.kind, this.title});

  @override
  Widget build(BuildContext context) {
    final isVideo = kind == MediaKind.video;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title ?? (isVideo ? 'Add a video' : 'Add a photo'),
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            _Option(
              icon: isVideo
                  ? Icons.videocam_outlined
                  : Icons.photo_camera_outlined,
              label: isVideo ? 'Record a video' : 'Take a photo',
              subtitle: 'Use the camera',
              onTap: () => Navigator.pop(context, _Source.camera),
            ),
            _Option(
              icon: Icons.photo_library_outlined,
              label: 'Choose from gallery',
              subtitle: isVideo ? 'Pick a saved video' : 'Pick a saved photo',
              onTap: () => Navigator.pop(context, _Source.gallery),
            ),
            if (kind == MediaKind.document)
              _Option(
                icon: Icons.upload_file_rounded,
                label: 'Choose a file',
                subtitle: 'PDF or image file',
                onTap: () => Navigator.pop(context, _Source.files),
              ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _Option({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(label, style: AppTextStyles.titleSmall),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      onTap: onTap,
    );
  }
}
