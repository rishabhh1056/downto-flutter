import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/status_chip.dart';
import 'package:nukkad_mart/consumer/features/referrals/data/referral_placeholder.dart';

/// UI-ONLY referral dashboard. No codes are generated, no commissions are
/// calculated and no balances are shown — every value reads "—" until the
/// referral program is built in a later milestone.
class ReferralDashboardPage extends StatelessWidget {
  const ReferralDashboardPage({super.key});

  String _display(num? value) => value == null ? '—' : '$value';

  void _copyLink(BuildContext context) {
    Clipboard.setData(
      const ClipboardData(
        text:
            'https://${ReferralPlaceholder.sampleLinkHost}${ReferralPlaceholder.sampleCode}',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Sample link copied. Your personal link will be available at launch.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Referral')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          // Notice
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.secondarySoft,
              borderRadius: AppRadius.mdAll,
              border: Border.all(
                color: AppColors.secondary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.secondary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'The referral program is launching soon. Figures below are placeholders.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Referral code card
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadius.lgAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Your referral code',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const Spacer(),
                    const StatusChip(
                      label: 'Sample',
                      color: Colors.white,
                      background: Color(0x33FFFFFF),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  ReferralPlaceholder.sampleCode,
                  style: AppTextStyles.headline.copyWith(
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Invite friends and family to discover shops on Nukkad Mart.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _copyLink(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share referral link'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Team summary
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.groups_outlined,
                    label: 'Total team',
                    value: _display(ReferralPlaceholder.totalTeam),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _StatCard(
                    icon: Icons.person_add_alt_outlined,
                    label: 'Direct referrals',
                    value: _display(ReferralPlaceholder.directReferrals),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _StatCard(
            icon: Icons.trending_up_rounded,
            label: 'Referral earnings',
            value: ReferralPlaceholder.earnings == null
                ? '—'
                : '${ReferralPlaceholder.earnings}',
            caption: 'Available after launch',
          ),
          const SizedBox(height: AppSpacing.xl),

          Text('Team levels', style: AppTextStyles.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Members joined through your network, by level',
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          for (var level = 1; level <= ReferralPlaceholder.levels; level++) ...[
            _LevelCard(level: level),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.lg),
          SecondaryButton(
            label: 'How referrals work',
            icon: Icons.help_outline_rounded,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Program details will be published at launch'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
  });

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
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.bodySmall),
                Text(value, style: AppTextStyles.titleLarge),
                if (caption != null)
                  Text(
                    caption!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int level;

  const _LevelCard({required this.level});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text(
              'L$level',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text('Level $level', style: AppTextStyles.titleSmall),
          ),
          _miniStat('Members', '—'),
          const SizedBox(width: AppSpacing.lg),
          _miniStat('Earnings', '—'),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      Text(value, style: AppTextStyles.titleSmall),
      Text(label, style: AppTextStyles.bodySmall.copyWith(fontSize: 11)),
    ],
  );
}
