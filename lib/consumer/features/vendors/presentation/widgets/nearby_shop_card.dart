import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/utils/contact_launcher.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';

/// Shop card for the "nearby shops" list of a category: logo, name, rating,
/// full address and quick actions (WhatsApp, Directions, Website, Instagram).
/// Tapping the card opens the shop page.
class NearbyShopCard extends StatelessWidget {
  final Vendor vendor;

  /// When set, the shop opens on this product subcategory.
  final String? subcategoryId;

  const NearbyShopCard({super.key, required this.vendor, this.subcategoryId});

  @override
  Widget build(BuildContext context) {
    final website = vendor.website;
    final instagram = vendor.instagram;
    final theme = ShopTheme.fromHex(vendor.colorHex);

    return Material(
      color: theme?.background ?? AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: theme?.border ?? AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.vendor(vendor.id, subcategoryId: subcategoryId),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(
                        BorderSide(color: AppColors.border),
                      ),
                    ),
                    child: InitialsAvatar(
                      name: vendor.shopName,
                      imageUrl: vendor.logoUrl,
                      tint: theme?.accent,
                      size: 52,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                vendor.shopName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.titleSmall,
                              ),
                            ),
                            if (vendor.isVerified) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: AppColors.info,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            _RatingBadge(rating: vendor.rating),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                [
                                  vendor.categoryName,
                                  if (vendor.distanceKm != null)
                                    '${vendor.distanceKm!.toStringAsFixed(1)} km',
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _InfoLine(
                icon: Icons.location_on_outlined,
                text: vendor.fullAddress,
                maxLines: 2,
              ),
              if (vendor.openHours.isNotEmpty) ...[
                const SizedBox(height: 6),
                _InfoLine(
                  icon: Icons.schedule_rounded,
                  text: 'Open ${vendor.openHours}',
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              const Divider(height: AppSpacing.lg),
              Row(
                children: [
                  _ActionButton(
                    icon: Icons.chat_rounded,
                    label: 'WhatsApp',
                    color: AppColors.whatsapp,
                    onTap: () => ContactLauncher.whatsApp(
                      context,
                      vendor.whatsapp,
                      message:
                          'Hi ${vendor.shopName}, I found your shop on Nukkad Mart.',
                    ),
                  ),
                  _ActionButton(
                    icon: Icons.directions_rounded,
                    label: 'Directions',
                    color: AppColors.info,
                    onTap: () =>
                        ContactLauncher.directions(context, vendor.mapQuery),
                  ),
                  if (website != null)
                    _ActionButton(
                      icon: Icons.language_rounded,
                      label: 'Website',
                      color: AppColors.primary,
                      onTap: () => ContactLauncher.website(context, website),
                    ),
                  if (instagram != null)
                    _ActionButton(
                      icon: Icons.camera_alt_outlined,
                      label: 'Instagram',
                      color: AppColors.reels,
                      onTap: () =>
                          ContactLauncher.instagram(context, instagram),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: const BoxDecoration(
        color: AppColors.successSoft,
        borderRadius: AppRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.star_rounded, size: 13, color: AppColors.success),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const _InfoLine({required this.icon, required this.text, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall,
          ),
        ),
      ],
    );
  }
}

/// Round tinted icon with a small label underneath.
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mdAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 19, color: color),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
