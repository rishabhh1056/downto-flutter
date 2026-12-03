import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';
import 'package:nukkad_mart/core/widgets/double_back_to_exit.dart';

/// Shared layout of the sign-in screens: warm header gradient, logo,
/// title + subtitle, then the screen's form in a white card.
class AuthScaffold extends StatelessWidget {
  final String title;
  final Widget subtitle;
  final Widget child;

  /// Small step indicator, e.g. "Step 2 of 3".
  final String? step;
  final VoidCallback? onBack;
  final String backTooltip;

  /// Root screen of the app (nothing behind it): back asks twice to exit.
  final bool exitOnBack;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.step,
    this.onBack,
    this.backTooltip = 'Back',
    this.exitOnBack = false,
  });

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.headerWarm,
              AppColors.headerWarmSoft,
              AppColors.background,
            ],
            stops: [0, 0.35, 0.7],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const AppLogo(height: 30),
                    if (onBack != null)
                      Positioned(
                        left: AppSpacing.xs,
                        child: IconButton(
                          tooltip: backTooltip,
                          onPressed: onBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    AppSpacing.xxl,
                    AppSpacing.screen,
                    AppSpacing.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (step != null) ...[
                        Text(
                          step!.toUpperCase(),
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.secondary,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                      Text(title, style: AppTextStyles.headline),
                      const SizedBox(height: AppSpacing.sm),
                      DefaultTextStyle(
                        style: AppTextStyles.bodyMedium,
                        child: subtitle,
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.lgAll,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return exitOnBack ? DoubleBackToExit(child: page) : page;
  }
}
