import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/auth/data/auth_repository.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/providers/auth_provider.dart';
import 'package:nukkad_mart/consumer/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';

/// Step 3 of sign-in (new numbers only): basic customer details.
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _email = TextEditingController();
  final _pincode = TextEditingController();
  late final String _mobile = ref.read(authProvider).verifiedMobile ?? '';
  late final _mobileField = TextEditingController(
    text: Formatters.phone(_mobile),
  );
  bool _saving = false;
  String _role = AccountRole.consumer;

  @override
  void dispose() {
    for (final c in [_name, _city, _email, _pincode, _mobileField]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final user = await ref
          .read(authProvider.notifier)
          .register(
            CustomerProfile(
              name: _name.text.trim(),
              mobile: _mobile,
              city: _city.text.trim(),
              email: _email.text.trim(),
              pincode: _pincode.text.trim(),
              role: _role,
            ),
          );
      if (mounted) {
        context.go(
          user.isShopkeeper ? AppRoutes.shopkeeperHome : AppRoutes.home,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is AuthException
                  ? e.message
                  : 'Could not create your account. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: 'Step 3 of 3',
      title: 'Create your account',
      subtitle: const Text(
        'Just a few details so shops can reply to your enquiries.',
      ),
      onBack: () => context.go(AppRoutes.login),
      backTooltip: 'Use a different number',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: AccountRole.consumer,
                    icon: Icon(Icons.person_outline_rounded),
                    label: Text('Consumer'),
                  ),
                  ButtonSegment(
                    value: AccountRole.shopkeeper,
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
              label: 'Full name',
              hint: 'e.g. Rohit Sharma',
              controller: _name,
              isRequired: true,
              validator: Validators.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Mobile number',
              controller: _mobileField,
              enabled: false,
              prefixIcon: Icons.verified_rounded,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'City',
              hint: 'e.g. Jaipur',
              controller: _city,
              isRequired: true,
              validator: Validators.city,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'PIN code',
              hint: '6-digit PIN code',
              controller: _pincode,
              isRequired: true,
              validator: Validators.pincode,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              label: 'Email',
              hint: 'you@example.com (optional)',
              controller: _email,
              validator: Validators.optionalEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.xxl),
            PrimaryButton(
              label: 'Create account',
              isLoading: _saving,
              onPressed: _register,
            ),
          ],
        ),
      ),
    );
  }
}
