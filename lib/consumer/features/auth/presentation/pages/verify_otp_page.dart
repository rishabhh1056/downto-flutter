import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/widgets/otp_input.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';

/// Step 2 of sign-in: enter the OTP. Existing numbers go straight to Home,
/// new numbers continue to registration.
class VerifyOtpPage extends ConsumerStatefulWidget {
  const VerifyOtpPage({super.key});

  @override
  ConsumerState<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends ConsumerState<VerifyOtpPage> {
  static const _otpLength = 6;
  static const _resendAfter = 30;

  final _otp = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _resendAfter;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otp.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendAfter);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  Future<void> _verify() async {
    if (_verifying) return;
    if (_otp.text.length != _otpLength) {
      setState(() => _error = 'Enter the $_otpLength-digit OTP');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      final role = ref.read(authProvider).otpRole;
      final existing = await ref
          .read(authProvider.notifier)
          .verifyOtp(_otp.text);
      if (!mounted) return;
      if (existing == null) {
        // New number for this role: consumer -> details form, shopkeeper ->
        // shop onboarding + registration.
        context.go(
          role == SessionRole.shopkeeper
              ? AppRoutes.shopkeeperRegister
              : AppRoutes.register,
        );
      } else {
        context.go(
          existing.isShopkeeper ? AppRoutes.shopkeeperHome : AppRoutes.home,
        );
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not verify OTP. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend(String mobile) async {
    setState(() => _resending = true);
    try {
      await ref
          .read(authProvider.notifier)
          .sendOtp(mobile, role: ref.read(authProvider).otpRole);
      if (!mounted) return;
      _otp.clear();
      setState(() => _error = null);
      _startTimer();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('OTP sent again')));
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  void _changeNumber() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    final mobile = ref.watch(authProvider.select((s) => s.otpMobile)) ?? '';
    final isMock = ref.watch(authRepositoryProvider) is MockAuthRepository;

    return AuthScaffold(
      step: 'Step 2 of 3',
      title: 'Verify your number',
      onBack: _changeNumber,
      backTooltip: 'Change number',
      subtitle: Text.rich(
        TextSpan(
          text:
              '${ref.watch(authProvider.select((s) => s.otpRole)) == SessionRole.shopkeeper ? 'Shopkeeper login. ' : ''}'
              'Enter the $_otpLength-digit code sent to ',
          children: [
            TextSpan(
              text: Formatters.phone(mobile),
              style: AppTextStyles.titleSmall,
            ),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OtpInput(
            controller: _otp,
            length: _otpLength,
            hasError: _error != null,
            onCompleted: (_) => _verify(),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _error!,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          ],
          if (isMock) ...[
            const SizedBox(height: AppSpacing.md),
            // MOCK — remove with MockAuthRepository; no SMS is sent yet.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                color: AppColors.infoSoft,
                borderRadius: AppRadius.smAll,
              ),
              child: Text(
                'Demo mode: SMS is not connected yet. Use OTP ${MockAuthRepository.demoOtp}',
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.info),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Verify & continue',
            isLoading: _verifying,
            onPressed: _verify,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Didn't get the code?",
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              _secondsLeft > 0
                  ? Text(
                      'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  : TextButton(
                      onPressed: _resending ? null : () => _resend(mobile),
                      child: const Text('Resend OTP'),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
