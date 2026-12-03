import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';

/// Step 1 of sign-in: enter mobile number and request an OTP.
class SendOtpPage extends ConsumerStatefulWidget {
  const SendOtpPage({super.key});

  @override
  ConsumerState<SendOtpPage> createState() => _SendOtpPageState();
}

class _SendOtpPageState extends ConsumerState<SendOtpPage> {
  final _formKey = GlobalKey<FormState>();
  final _mobile = TextEditingController();
  bool _sending = false;

  /// Which account to log in to: the same number can be both.
  String _role = SessionRole.consumer;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    try {
      await ref
          .read(authProvider.notifier)
          .sendOtp(_mobile.text.trim(), role: _role);
      if (mounted) context.push(AppRoutes.verifyOtp);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is AuthException
                  ? e.message
                  : 'Could not send OTP. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: 'Step 1 of 3',
      title: 'Welcome to ${AppConstants.appName}',
      exitOnBack: true,
      subtitle: const Text(
        'Enter your mobile number. We will send you a 6-digit OTP to verify it.',
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: SessionRole.consumer,
                    icon: Icon(Icons.person_outline_rounded),
                    label: Text('Consumer'),
                  ),
                  ButtonSegment(
                    value: SessionRole.shopkeeper,
                    icon: Icon(Icons.storefront_outlined),
                    label: Text('Shopkeeper'),
                  ),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Mobile number',
              hint: '10-digit mobile number',
              controller: _mobile,
              isRequired: true,
              prefixText: '+91',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              validator: Validators.mobile,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Send OTP',
              isLoading: _sending,
              onPressed: _sendOtp,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'By continuing you agree to our Terms & Conditions and Privacy Policy.',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
