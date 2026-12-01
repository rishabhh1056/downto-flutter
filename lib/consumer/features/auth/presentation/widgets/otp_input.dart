import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// [length] digit boxes backed by one invisible text field, so typing,
/// pasting and backspace behave like a normal input.
class OtpInput extends StatefulWidget {
  final TextEditingController controller;
  final int length;
  final bool hasError;
  final ValueChanged<String>? onCompleted;

  const OtpInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.hasError = false,
    this.onCompleted,
  });

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
    _focus.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(child: _box(i, text)),
            ],
          ],
        ),
        // The real input: transparent, covering the boxes.
        Positioned.fill(
          child: TextField(
            controller: widget.controller,
            focusNode: _focus,
            autofocus: true,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(widget.length),
            ],
            showCursor: false,
            enableInteractiveSelection: false,
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              counterText: '',
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (value) {
              if (value.length == widget.length) {
                widget.onCompleted?.call(value);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _box(int index, String text) {
    final filled = index < text.length;
    final active =
        _focus.hasFocus && index == text.length.clamp(0, widget.length - 1);
    final borderColor = widget.hasError
        ? AppColors.error
        : active
        ? AppColors.primary
        : (filled ? AppColors.borderStrong : AppColors.border);

    return AspectRatio(
      aspectRatio: 0.9,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.surface : AppColors.surfaceMuted,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: borderColor, width: active ? 1.6 : 1),
        ),
        child: Text(filled ? text[index] : '', style: AppTextStyles.titleLarge),
      ),
    );
  }
}
