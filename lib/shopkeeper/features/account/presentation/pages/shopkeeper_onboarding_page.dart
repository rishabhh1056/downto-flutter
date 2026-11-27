import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/widgets/app_logo.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/widgets/app_buttons.dart';

/// Shown when a user switches to Shopkeeper without a shop account.
class ShopkeeperOnboardingPage extends StatefulWidget {
  const ShopkeeperOnboardingPage({super.key});

  @override
  State<ShopkeeperOnboardingPage> createState() =>
      _ShopkeeperOnboardingPageState();
}

class _ShopkeeperOnboardingPageState extends State<ShopkeeperOnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  static const _slides = <(IconData, Color, String, String)>[
    (
      Icons.storefront_rounded,
      AppColors.primary,
      'Bring your shop online',
      'Create your shop page on ${AppConstants.appName} and reach customers in your city.',
    ),
    (
      Icons.inventory_2_rounded,
      Color(0xFF6A3FB5),
      'List your products',
      'Add products with price and details. Customers discover them while browsing and searching.',
    ),
    (
      Icons.forum_rounded,
      AppColors.success,
      'Get direct enquiries',
      'Customers send enquiries, call or WhatsApp you directly.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _slides.length - 1;

  void _next() {
    if (_isLast) {
      context.push(AppRoutes.shopkeeperRegister);
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            stops: [0, 0.45, 1],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.screen,
                  0,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const AppLogo(height: 30),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Back to shopping',
                          onPressed: () => context.go(AppRoutes.home),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const Spacer(),
                        if (!_isLast)
                          TextButton(
                            onPressed: () => _controller.animateToPage(
                              _slides.length - 1,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                            ),
                            child: const Text('Skip'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) => _Slide(
                    icon: _slides[i].$1,
                    color: _slides[i].$2,
                    title: _slides[i].$3,
                    message: _slides[i].$4,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? AppColors.primary
                            : AppColors.borderStrong,
                        borderRadius: AppRadius.pillAll,
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.xxl,
                  AppSpacing.screen,
                  AppSpacing.lg,
                ),
                child: PrimaryButton(
                  label: _isLast ? 'Register my shop' : 'Next',
                  icon: _isLast ? Icons.storefront_outlined : null,
                  onPressed: _next,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Text(
                  'Takes about 2 minutes',
                  style: AppTextStyles.bodySmall.copyWith(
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
}

class _Slide extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String message;

  const _Slide({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 116,
              height: 116,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: color),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.headline,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
