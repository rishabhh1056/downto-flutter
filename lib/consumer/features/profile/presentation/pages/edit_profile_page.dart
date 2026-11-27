import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/utils/validators.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';
import 'package:nukkad_mart/core/widgets/app_text_field.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';
import 'package:nukkad_mart/consumer/features/profile/domain/customer_profile.dart';
import 'package:nukkad_mart/consumer/features/profile/presentation/providers/profile_provider.dart';

class EditProfilePage extends ConsumerWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: AsyncValueView<CustomerProfile>(
        value: ref.watch(profileProvider),
        onRetry: () => ref.invalidate(profileProvider),
        data: (p) => _EditForm(profile: p),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  final CustomerProfile profile;

  const _EditForm({required this.profile});

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _email = TextEditingController(text: widget.profile.email);
  late final _city = TextEditingController(text: widget.profile.city);
  late final _pincode = TextEditingController(text: widget.profile.pincode);
  late final _mobile = TextEditingController(
    text: Formatters.phone(widget.profile.mobile),
  );
  bool _saving = false;

  @override
  void dispose() {
    _mobile.dispose();
    _name.dispose();
    _email.dispose();
    _city.dispose();
    _pincode.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    await ref
        .read(profileProvider.notifier)
        .save(
          widget.profile.copyWith(
            name: _name.text.trim(),
            email: _email.text.trim(),
            city: _city.text.trim(),
            pincode: _pincode.text.trim(),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          Center(child: InitialsAvatar(name: widget.profile.name, size: 84)),
          const SizedBox(height: AppSpacing.xxl),
          AppTextField(
            label: 'Full name',
            controller: _name,
            isRequired: true,
            validator: Validators.name,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Mobile number',
            controller: _mobile,
            enabled: false,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Email',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.optionalEmail,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'City',
            controller: _city,
            isRequired: true,
            validator: Validators.city,
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'PIN code',
            controller: _pincode,
            isRequired: true,
            validator: Validators.pincode,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: 'Save changes',
            isLoading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
