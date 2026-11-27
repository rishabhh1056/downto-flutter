import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// Segmented "Consumer | Shopkeeper" toggle shown at the top of both
/// dashboards. Selecting a side navigates to that dashboard's home.
class AppModeSwitch extends StatelessWidget {
  final AppMode current;

  const AppModeSwitch({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.modeTrack,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: AppColors.modeTrackBorder),
      ),
      child: Row(
        // Stretch so the selected pill fills the track height (not just the text).
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final mode in AppMode.values)
            Expanded(
              child: _Segment(
                mode: mode,
                selected: mode == current,
                onTap: mode == current
                    ? null
                    : () => context.go(mode.homeRoute),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  final AppMode mode;
  final bool selected;
  final VoidCallback? onTap;

  const _Segment({required this.mode, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: '${mode.label} dashboard',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadius.pillAll,
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x1A1F3C88),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  mode.icon,
                  size: 19,
                  color: selected ? AppColors.primary : color,
                ),
                const SizedBox(width: 8),
                Text(
                  mode.label,
                  style: AppTextStyles.titleSmall.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
