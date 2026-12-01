import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';
import 'package:nukkad_mart/core/widgets/app_mode_switch.dart';
import 'package:nukkad_mart/core/widgets/app_search_bar.dart';

/// Dashboard header shared by Consumer and Shopkeeper:
/// warm gradient, title/location row, round actions, mode toggle and
/// (optionally) a search bar. Scrolls with the page content.
class AppHeader extends StatelessWidget {
  final AppMode mode;
  final String title;
  final String? subtitle;
  final IconData leadingIcon;
  final VoidCallback? onTitleTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  /// When set, a red "Reels" pill button is shown next to the actions.
  final VoidCallback? onReelsTap;
  final bool hasNotificationBadge;

  /// When set, a cart button with an item-count badge is shown.
  final VoidCallback? onCartTap;
  final int cartCount;

  /// Shows the Nukkad Mart logo in a top row together with the actions;
  /// the title/location row then sits below it.
  final bool showBrand;

  /// When set, a tappable search bar is shown below the toggle.
  final VoidCallback? onSearchTap;
  final String searchHint;

  const AppHeader({
    super.key,
    required this.mode,
    required this.title,
    this.subtitle,
    this.leadingIcon = Icons.location_on_outlined,
    this.onTitleTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onReelsTap,
    this.hasNotificationBadge = false,
    this.onCartTap,
    this.cartCount = 0,
    this.showBrand = true,
    this.onSearchTap,
    this.searchHint = 'Search "sarees, phones, sofas…"',
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.headerWarm,
            AppColors.headerWarmSoft,
            AppColors.background,
          ],
          stops: [0, 0.6, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          MediaQuery.paddingOf(context).top + AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showBrand) ...[
              Row(
                children: [
                  // Shrinks on very narrow screens instead of pushing the actions out.
                  const Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AppLogo(height: 34),
                      ),
                    ),
                  ),
                  ..._actions(),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _title(compact: true),
            ] else
              Row(
                children: [
                  Expanded(child: _title()),
                  ..._actions(),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            AppModeSwitch(current: mode),
            if (onSearchTap != null) ...[
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: AppRadius.lgAll,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: AppSearchBar(
                  onTap: onSearchTap,
                  hint: searchHint,
                  filled: false,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

extension on AppHeader {
  /// Location / shop name block. [compact] is the smaller variant used under the logo row.
  Widget _title({bool compact = false}) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: onTitleTap,
        borderRadius: AppRadius.mdAll,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              leadingIcon,
              size: compact ? 20 : 22,
              color: AppColors.textPrimary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headline.copyWith(
                            fontSize: compact ? 17 : 21,
                          ),
                        ),
                      ),
                      if (onTitleTap != null)
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
                    ],
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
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
    );
  }

  /// Actions are shown only when they do something.
  List<Widget> _actions() => [
    if (onReelsTap != null) ...[
      const SizedBox(width: AppSpacing.sm),
      _ReelsButton(onTap: onReelsTap!),
    ],
    if (onCartTap != null) ...[
      const SizedBox(width: AppSpacing.sm),
      _RoundAction(
        icon: Icons.shopping_bag_outlined,
        tooltip: 'Enquiry cart',
        badge: cartCount > 0,
        badgeLabel: cartCount > 0 ? '$cartCount' : null,
        onTap: onCartTap,
      ),
    ],
    if (onNotificationsTap != null) ...[
      const SizedBox(width: AppSpacing.sm),
      _RoundAction(
        icon: Icons.notifications_none_rounded,
        tooltip: 'Notifications',
        badge: hasNotificationBadge,
        onTap: onNotificationsTap,
      ),
    ],
    if (onProfileTap != null) ...[
      const SizedBox(width: AppSpacing.sm),
      _RoundAction(
        icon: Icons.person_outline_rounded,
        tooltip: 'Profile',
        onTap: onProfileTap,
      ),
    ],
  ];
}

class _ReelsButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ReelsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Watch shop reels',
      child: Material(
        color: AppColors.reels,
        borderRadius: AppRadius.pillAll,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.pillAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.textOnPrimary,
                  size: 20,
                ),
                const SizedBox(width: 3),
                Text(
                  'Reels',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textOnPrimary,
                    fontSize: 13.5,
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

class _RoundAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool badge;
  final String? badgeLabel;
  final VoidCallback? onTap;

  const _RoundAction({
    required this.icon,
    required this.tooltip,
    this.badge = false,
    this.badgeLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.75),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Badge(
              isLabelVisible: badge,
              label: badgeLabel == null ? null : Text(badgeLabel!),
              smallSize: 9,
              backgroundColor: AppColors.error,
              alignment: const AlignmentDirectional(0.45, -0.5),
              child: Icon(icon, size: 23, color: AppColors.textPrimary),
            ),
          ),
        ),
      ),
    );
  }
}
