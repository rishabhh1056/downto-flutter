import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// Search field. With [onTap] and no [controller] it acts as a tappable
/// entry point (e.g. Home header) that opens the search screen.
class AppSearchBar extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final bool autofocus;

  /// Grey filled style (default). Set false for a white bar on tinted backgrounds.
  final bool filled;

  const AppSearchBar({
    super.key,
    this.hint = 'Search products, shops & categories',
    this.controller,
    this.focusNode,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.autofocus = false,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    if (ctrl == null) {
      return onTap != null ? _tappable() : _field(const TextEditingValue());
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: ctrl,
      builder: (context, value, _) => _field(value),
    );
  }

  Widget _tappable() {
    final radius = filled ? AppRadius.mdAll : AppRadius.lgAll;
    return Material(
      color: filled ? AppColors.surfaceMuted : AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: SizedBox(
          height: filled ? 46 : 54,
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.md),
              Icon(
                Icons.search_rounded,
                color: AppColors.textPrimary,
                size: filled ? 22 : 25,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingValue value) {
    const noBorder = OutlineInputBorder(
      borderRadius: AppRadius.mdAll,
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: AppTextStyles.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surfaceMuted,
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 22,
          color: AppColors.textSecondary,
        ),
        suffixIcon: value.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () {
                  controller?.clear();
                  onClear?.call();
                },
              ),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: noBorder,
        enabledBorder: noBorder,
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: AppColors.primary, width: 1.2),
        ),
      ),
    );
  }
}
