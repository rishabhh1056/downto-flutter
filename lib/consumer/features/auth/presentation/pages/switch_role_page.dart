import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';

/// One number, two roles: a signed-in consumer opening the Shopkeeper
/// dashboard (or the other way round) verifies the same number once more for
/// that role. If the number has no account for the role yet, the normal
/// registration follows after the OTP.
class SwitchRolePage extends ConsumerStatefulWidget {
  final String role;

  const SwitchRolePage({super.key, required this.role});

  @override
  ConsumerState<SwitchRolePage> createState() => _SwitchRolePageState();
}

class _SwitchRolePageState extends ConsumerState<SwitchRolePage> {
  bool _sending = false;

  bool get _isShop => widget.role == SessionRole.shopkeeper;
  String get _label => _isShop ? 'Shopkeeper' : 'Consumer';

  Future<void> _sendOtp(String phone) async {
    setState(() => _sending = true);
    try {
      await ref.read(authProvider.notifier).sendOtp(phone, role: widget.role);
      if (mounted) context.push(AppRoutes.verifyOtp);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is AuthException
                ? e.message
                : 'Could not send OTP. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final phone =
        auth.phone ??
        ref
            .read(sharedPreferencesProvider)
            .getString(PrefKeys.customerSession) ??
        '';

    // Already verified for this role (e.g. after login): nothing to do here.
    final alreadyThere = _isShop
        ? ref
                  .read(sharedPreferencesProvider)
                  .getString(PrefKeys.shopkeeperToken) !=
              null
        : auth.hasConsumer;
    if (alreadyThere) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.go(_isShop ? AppRoutes.shopkeeperHome : AppRoutes.home);
        }
      });
    }

    final otherHome = _isShop ? AppRoutes.home : AppRoutes.shopkeeperHome;
    return AuthScaffold(
      title: 'Continue as $_label',
      exitOnBack: true,
      subtitle: Text(
        _isShop
            ? 'Your number can also run a shop. Verify it once to open the Shopkeeper dashboard.'
            : 'Verify your number once to use the Consumer app.',
      ),
      // Going back leaves this role's screens: back to the other dashboard
      // (always available, since this screen is only reachable when signed in).
      onBack: () => context.go(otherHome),
      backTooltip: 'Back',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    phone.isEmpty ? 'Your number' : Formatters.phone(phone),
                    style: AppTextStyles.titleSmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Send OTP',
            isLoading: _sending,
            onPressed: phone.isEmpty ? null : () => _sendOtp(phone),
          ),
        ],
      ),
    );
  }
}
