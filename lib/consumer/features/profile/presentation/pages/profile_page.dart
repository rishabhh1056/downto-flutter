import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/providers/profile_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to send enquiries.',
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
    if (confirm == true && context.mounted) {
      await ref.read(authProvider.notifier).signOut();
      if (context.mounted) context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: AsyncValueView<CustomerProfile>(
        value: profile,
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            _ProfileHeader(profile: p),
            const SizedBox(height: AppSpacing.lg),
            _Group(
              title: 'My activity',
              items: [
                _Item(
                  Icons.forum_outlined,
                  'My Inquiries',
                  () => context.go(AppRoutes.inquiries),
                ),
                _Item(
                  Icons.favorite_border_rounded,
                  'Wishlist',
                  () => context.go(AppRoutes.wishlist),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _Group(
              title: 'Referral program',
              items: [
                _Item(
                  Icons.group_add_outlined,
                  'My Referral',
                  () => context.push(AppRoutes.referral),
                ),
                _Item(
                  Icons.trending_up_rounded,
                  'My Earnings',
                  () => context.push(AppRoutes.info(InfoPageType.earnings)),
                  badge: 'Soon',
                ),
                _Item(
                  Icons.account_balance_wallet_outlined,
                  'Wallet',
                  () => context.push(AppRoutes.info(InfoPageType.wallet)),
                  badge: 'Soon',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _Group(
              title: 'App',
              items: [
                _Item(
                  Icons.settings_outlined,
                  'Settings',
                  () => context.push(AppRoutes.info(InfoPageType.settings)),
                ),
                _Item(
                  Icons.storefront_outlined,
                  'About Us',
                  () => context.push(AppRoutes.info(InfoPageType.about)),
                ),
                _Item(
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  () => context.push(AppRoutes.info(InfoPageType.privacy)),
                ),
                _Item(
                  Icons.description_outlined,
                  'Terms & Conditions',
                  () => context.push(AppRoutes.info(InfoPageType.terms)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _Group(
              items: [
                _Item(
                  Icons.logout_rounded,
                  'Logout',
                  () => _logout(context, ref),
                  destructive: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            const Center(child: AppLogo(height: 30)),
            const SizedBox(height: AppSpacing.xs),
            Center(
              child: Text(
                'Version 1.0.0',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final CustomerProfile profile;

  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          InitialsAvatar(
            name: profile.name,
            imageUrl: profile.avatarUrl,
            size: 60,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: AppTextStyles.titleMedium),
                const SizedBox(height: 2),
                Text(
                  Formatters.phone(profile.mobile),
                  style: AppTextStyles.bodyMedium,
                ),
                if (profile.city.isNotEmpty)
                  Text(
                    profile.pincode.isEmpty
                        ? profile.city
                        : '${profile.city} - ${profile.pincode}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.editProfile),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }
}

class _Item {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? badge;
  final bool destructive;

  const _Item(
    this.icon,
    this.label,
    this.onTap, {
    this.badge,
    this.destructive = false,
  });
}

class _Group extends StatelessWidget {
  final String? title;
  final List<_Item> items;

  const _Group({this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              title!.toUpperCase(),
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 0.6,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(indent: 56),
                ListTile(
                  leading: Icon(
                    items[i].icon,
                    color: items[i].destructive
                        ? AppColors.error
                        : AppColors.textSecondary,
                  ),
                  title: Text(
                    items[i].label,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: items[i].destructive
                          ? AppColors.error
                          : AppColors.textPrimary,
                    ),
                  ),
                  trailing: items[i].destructive
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (items[i].badge != null)
                              StatusChip(
                                label: items[i].badge!,
                                color: AppColors.secondary,
                              ),
                            const SizedBox(width: AppSpacing.xs),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                  onTap: items[i].onTap,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
