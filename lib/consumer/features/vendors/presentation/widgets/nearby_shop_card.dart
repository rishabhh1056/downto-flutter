import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nukkad_mart/core/location/distance.dart';
import 'package:nukkad_mart/core/location/location_providers.dart';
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
class NearbyShopCard extends ConsumerWidget {
  final Vendor vendor;

  /// When set, the shop opens on this product subcategory.
  final String? subcategoryId;

  const NearbyShopCard({super.key, required this.vendor, this.subcategoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                      size: 66,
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
                                style: AppTextStyles.titleMedium.copyWith(
                                  fontSize: 17,
                                ),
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
                                vendor.categoryName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        _DistanceLine(vendor: vendor),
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
                    icon: FontAwesomeIcons.whatsapp,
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
                    onTap: () => ContactLauncher.directions(
                      context,
                      vendor.mapQuery,
                      latitude: vendor.latitude,
                      longitude: vendor.longitude,
                    ),
                  ),
                  // Always shown; without data the button is dimmed and a tap
                  // explains that the shop has not added the link.
                  _ActionButton(
                    icon: Icons.language_rounded,
                    label: 'Website',
                    color: AppColors.primary,
                    enabled: website != null,
                    onTap: () => website != null
                        ? ContactLauncher.website(context, website)
                        : _notAdded(context, 'website'),
                  ),
                  _ActionButton(
                    icon: FontAwesomeIcons.instagram,
                    label: 'Instagram',
                    color: _instagramColor,
                    enabled: instagram != null,
                    onTap: () => instagram != null
                        ? ContactLauncher.instagram(context, instagram)
                        : _notAdded(context, 'Instagram page'),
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

extension on NearbyShopCard {
  void _notAdded(BuildContext context, String what) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${vendor.shopName} has not added a $what yet')),
      );
  }
}

/// Instagram brand pink.
const _instagramColor = Color(0xFFE1306C);

/// "1 km 900 m away": distance from the user to the shop. Shown only when the
/// user's location and the shop's position are known (location allowed,
/// address found); nothing is shown otherwise.
class _DistanceLine extends ConsumerWidget {
  final Vendor vendor;

  const _DistanceLine({required this.vendor});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meters = ref
        .watch(
          shopDistanceProvider((
            id: vendor.id,
            address: vendor.fullAddress,
            lat: vendor.latitude,
            lng: vendor.longitude,
          )),
        )
        .value;
    if (meters == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(Icons.near_me_rounded, size: 15, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            '${Distance.format(meters)} away',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium,
          ),
        ),
      ],
    );
  }
}

/// Round tinted icon with a small label underneath.
class _ActionButton extends StatelessWidget {
  /// A Material [IconData] or a Font Awesome brand icon ([FaIconData]).
  final Object icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  /// false = no data for this action: shown greyed out (tap explains why).
  final bool enabled;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final tone = enabled ? color : AppColors.textMuted;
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
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tone.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: icon is FaIconData
                      ? FaIcon(icon as FaIconData, size: 16, color: tone)
                      : Icon(icon as IconData, size: 16, color: tone),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: enabled
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                    fontSize: 10.5,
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
