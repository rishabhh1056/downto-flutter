import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// Row of round shortcuts on a white card (Refer, All Shops, Wishlist...).
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.card_giftcard_rounded,
        'Refer',
        AppColors.secondary,
        () => context.push(AppRoutes.referral),
      ),
      (
        Icons.storefront_rounded,
        'All Shops',
        const Color(0xFF6A3FB5),
        () => context.push(AppRoutes.shops),
      ),
      (
        Icons.favorite_rounded,
        'Wishlist',
        AppColors.wishlist,
        () => context.go(AppRoutes.wishlist),
      ),
      (
        Icons.forum_rounded,
        'Inquiries',
        AppColors.info,
        () => context.go(AppRoutes.inquiries),
      ),
      (
        Icons.account_balance_wallet_rounded,
        'Wallet',
        AppColors.success,
        () => context.push(AppRoutes.info(InfoPageType.wallet)),
      ),
    ];

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.lg,
          horizontal: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.xlAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            for (final a in actions)
              Expanded(
                child: InkWell(
                  onTap: a.$4,
                  borderRadius: AppRadius.mdAll,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: a.$3.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(a.$1, color: a.$3, size: 23),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          a.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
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
