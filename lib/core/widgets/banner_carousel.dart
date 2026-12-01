import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'app_network_image.dart';

/// View-model for one carousel slide (kept UI-only so any feature can map
/// its own model into it).
class BannerSlide {
  final String imageUrl;
  final String title;
  final String? subtitle;
  final String? ctaLabel;
  final VoidCallback? onTap;

  const BannerSlide({
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.ctaLabel,
    this.onTap,
  });
}

/// Swipeable promo banners with a page indicator.
class BannerCarousel extends StatefulWidget {
  final List<BannerSlide> slides;
  final double aspectRatio;

  const BannerCarousel({
    super.key,
    required this.slides,
    this.aspectRatio = 2.2,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _controller = PageController(viewportFraction: 0.92);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slides.isEmpty) return const SizedBox.shrink();
    final width = MediaQuery.sizeOf(context).width * 0.92;

    return Column(
      children: [
        SizedBox(
          height: width / widget.aspectRatio,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.slides.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _Slide(slide: widget.slides[i]),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.slides.length, (i) {
            final active = i == _index;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.borderStrong,
                borderRadius: AppRadius.pillAll,
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Slide extends StatelessWidget {
  final BannerSlide slide;

  const _Slide({required this.slide});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.lgAll,
      child: Material(
        color: AppColors.surfaceMuted,
        child: InkWell(
          onTap: slide.onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(url: slide.imageUrl),
              // Image-only banners (no text) keep the picture clean.
              if (slide.title.isNotEmpty)
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xCC0E1A3A), Color(0x330E1A3A)],
                    ),
                  ),
                ),
              if (slide.title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        slide.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      if (slide.subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          slide.subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      if (slide.ctaLabel != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: AppRadius.pillAll,
                          ),
                          child: Text(
                            slide.ctaLabel!,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
