import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:url_launcher/url_launcher.dart';

/// Colour / icon of a custom enquiry status (same on both dashboards).
extension CustomEnquiryStatusUi on CustomEnquiryStatus {
  Color get color => switch (this) {
    CustomEnquiryStatus.open => AppColors.info,
    CustomEnquiryStatus.responded => AppColors.success,
    CustomEnquiryStatus.closed => AppColors.textMuted,
  };

  IconData get icon => switch (this) {
    CustomEnquiryStatus.open => Icons.hourglass_top_rounded,
    CustomEnquiryStatus.responded => Icons.reply_rounded,
    CustomEnquiryStatus.closed => Icons.check_circle_outline_rounded,
  };
}

class CustomEnquiryStatusChip extends StatelessWidget {
  final CustomEnquiryStatus status;

  const CustomEnquiryStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) =>
      StatusChip(label: status.label, color: status.color, icon: status.icon);
}

/// Photo + video the customer attached: tap the photo to see it bigger, tap
/// the video to play it in the phone's player.
class CustomEnquiryMedia extends StatelessWidget {
  final CustomEnquiry enquiry;

  const CustomEnquiryMedia({super.key, required this.enquiry});

  @override
  Widget build(BuildContext context) {
    if (!enquiry.hasImage && !enquiry.hasVideo) return const SizedBox.shrink();
    return Row(
      children: [
        if (enquiry.hasImage)
          Expanded(
            child: _Tile(
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => Dialog(
                  insetPadding: const EdgeInsets.all(16),
                  clipBehavior: Clip.antiAlias,
                  child: InteractiveViewer(
                    child: AppNetworkImage(
                      url: enquiry.imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              label: 'Photo',
              icon: Icons.photo_outlined,
              child: AppNetworkImage(url: enquiry.imageUrl),
            ),
          ),
        if (enquiry.hasImage && enquiry.hasVideo)
          const SizedBox(width: AppSpacing.md),
        if (enquiry.hasVideo)
          Expanded(
            child: _Tile(
              onTap: () => launchUrl(
                Uri.parse(enquiry.videoUrl),
                mode: LaunchMode.externalApplication,
              ),
              label: 'Video',
              icon: Icons.videocam_outlined,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    url: enquiry.videoThumbnailUrl,
                    fallbackIcon: Icons.videocam_outlined,
                  ),
                  const Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final Widget child;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _Tile({
    required this.child,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Container(
        height: 130,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            child,
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: const BoxDecoration(
                  color: Color(0x99000000),
                  borderRadius: AppRadius.pillAll,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
