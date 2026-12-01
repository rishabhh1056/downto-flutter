import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/catalog/category_catalog.dart';
import 'package:nukkad_mart/core/catalog/category_visual.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/theme/shop_theme.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_mode_switch.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/widgets/shop_status_banner.dart';

/// "My Shop" tab: shop identity, details, settings and sign out.
class ShopProfilePage extends ConsumerWidget {
  const ShopProfilePage({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out of your shop?'),
        content: const Text(
          'You will return to the customer app. You will need to register or log in again to manage this shop.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await ref.read(shopAccountProvider.notifier).signOut();
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(shopAccountProvider);
    if (a == null) return const SizedBox.shrink();

    final iconKey =
        CategoryCatalog.categories
            .where((c) => c.id == a.categoryId)
            .firstOrNull
            ?.iconKey ??
        '';
    final visual = CategoryVisual.of(iconKey);
    // The shop's own colour: the same tint customers see on its card.
    final theme = ShopTheme.fromHex(a.colorHex);
    return Scaffold(
      appBar: AppBar(title: const Text('My Shop')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          const AppModeSwitch(current: AppMode.shopkeeper),
          const SizedBox(height: AppSpacing.lg),
          // Identity card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: theme?.background ?? AppColors.surface,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: theme?.border ?? AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InitialsAvatar(
                      name: a.shopName,
                      imageUrl: a.logoUrl,
                      tint: theme?.accent,
                      size: 60,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.shopName, style: AppTextStyles.titleLarge),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              StatusChip(
                                label: a.categoryName,
                                color: visual.color,
                                icon: visual.icon,
                              ),
                              StatusChip(
                                label: a.status.label,
                                color: a.status.color,
                                icon: a.status.icon,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  a.description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _Group(
            title: 'Shop details',
            trailing: TextButton.icon(
              onPressed: () => context.push(AppRoutes.shopkeeperEditShop),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
            ),
            children: [
              _Info(Icons.person_outline_rounded, 'Owner', a.ownerName),
              _Info(Icons.phone_outlined, 'Mobile', Formatters.phone(a.mobile)),
              _Info(
                Icons.chat_outlined,
                'WhatsApp',
                Formatters.phone(a.whatsapp),
              ),
              if (a.email.isNotEmpty)
                _Info(Icons.mail_outline_rounded, 'Email', a.email),
              _Info(
                Icons.location_on_outlined,
                'Address',
                '${a.area}, ${a.city}, ${a.state} - ${a.pincode}',
              ),
              if (a.openHours.isNotEmpty)
                _Info(Icons.schedule_rounded, 'Hours', a.openHours),
              _Info(
                Icons.event_outlined,
                'Registered',
                Formatters.date(a.createdAt),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _Group(
            title: 'More',
            children: [
              _Link(
                Icons.group_add_outlined,
                'Referral program',
                badge: 'Soon',
                onTap: () => _soon(context),
              ),
              _Link(
                Icons.insights_outlined,
                'Shop insights',
                badge: 'Soon',
                onTap: () => _soon(context),
              ),
              _Link(
                Icons.help_outline_rounded,
                'Help & support',
                onTap: () => _soon(context),
              ),
              _Link(
                Icons.logout_rounded,
                'Log out of shop',
                destructive: true,
                onTap: () => _signOut(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  static void _soon(BuildContext context) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Coming soon')));
}

class _Group extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final List<Widget> children;

  const _Group({required this.title, this.trailing, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.sm,
              0,
            ),
            child: Row(
              children: [
                Expanded(child: Text(title, style: AppTextStyles.titleSmall)),
                ?trailing,
                if (trailing == null) const SizedBox(height: 40),
              ],
            ),
          ),
          ...children,
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Info(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 7,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.md),
          SizedBox(
            width: 84,
            child: Text(label, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? badge;
  final bool destructive;
  final VoidCallback onTap;

  const _Link(
    this.icon,
    this.label, {
    this.badge,
    this.destructive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.textPrimary;
    return ListTile(
      leading: Icon(
        icon,
        color: destructive ? AppColors.error : AppColors.textSecondary,
      ),
      title: Text(
        label,
        style: AppTextStyles.titleSmall.copyWith(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
      trailing: destructive
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (badge != null)
                  StatusChip(label: badge!, color: AppColors.secondary),
                const SizedBox(width: AppSpacing.xs),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
      onTap: onTap,
    );
  }
}
