import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';

/// Shimmer (moving highlight) over skeleton placeholders, used instead of a
/// spinner while content loads. No extra package: one gradient sweeps across
/// every [SkeletonBox] inside [child] at once.
class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  static const _base = Color(0xFFE9ECF2);
  static const _highlight = Color(0xFFF7F8FB);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final t = _controller.value; // 0 -> 1
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [_base, _highlight, _base],
              stops: const [0.3, 0.5, 0.7],
              // Slide the band from fully left to fully right of the area.
              transform: _SlideTransform(t),
            ).createShader(bounds),
            child: child,
          );
        },
      ),
    );
  }
}

class _SlideTransform extends GradientTransform {
  final double t;

  const _SlideTransform(this.t);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    // -1 width .. +1 width
    return Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
  }
}

/// A grey rounded block: the placeholder for text, an image or a card.
/// Must sit inside a [Shimmer] to animate.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.radius = 8,
    this.circle = false,
  });

  /// A line of text.
  const SkeletonBox.line({super.key, this.width, this.height = 12})
    : radius = 6,
      circle = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white, // replaced by the shimmer gradient
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

/// List rows: image + two lines (default loader of lists and pages).
class ListSkeleton extends StatelessWidget {
  final int itemCount;

  const ListSkeleton({super.key, this.itemCount = 7});

  @override
  Widget build(BuildContext context) {
    // Works in a bounded page body (rows are clipped to the height) and when
    // placed in an unbounded sliver (rows take their natural height).
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.lg),
            const _ListRow(),
          ],
        ];
        final column = Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        );
        return Shimmer(
          child: constraints.hasBoundedHeight
              ? ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    maxHeight: double.infinity,
                    child: column,
                  ),
                )
              : column,
        );
      },
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        SkeletonBox(width: 64, height: 64, radius: 12),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox.line(height: 14),
              SizedBox(height: 8),
              SkeletonBox.line(width: 150),
              SizedBox(height: 8),
              SkeletonBox.line(width: 90),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shop cards (logo, name, address, action row).
class ShopCardsSkeleton extends StatelessWidget {
  final int itemCount;

  /// false when the skeleton sits inside another scrollable (sliver).
  final bool scrollable;

  const ShopCardsSkeleton({
    super.key,
    this.itemCount = 3,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: ListView.separated(
        shrinkWrap: !scrollable,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screen),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, _) => Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgAll,
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
            children: [
              Row(
                children: [
                  SkeletonBox(width: 66, height: 66, circle: true),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SkeletonBox.line(height: 16),
                        SizedBox(height: 10),
                        SkeletonBox.line(width: 130),
                        SizedBox(height: 10),
                        SkeletonBox.line(width: 90),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              SkeletonBox.line(),
              SizedBox(height: 8),
              SkeletonBox.line(width: 180),
              SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SkeletonBox(width: 32, height: 32, circle: true),
                  SkeletonBox(width: 32, height: 32, circle: true),
                  SkeletonBox(width: 32, height: 32, circle: true),
                  SkeletonBox(width: 32, height: 32, circle: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Product grid (2 columns: image + name + price).
class GridSkeleton extends StatelessWidget {
  final int itemCount;

  /// false when the skeleton sits inside another scrollable (sliver).
  final bool scrollable;

  const GridSkeleton({super.key, this.itemCount = 6, this.scrollable = true});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: GridView.builder(
        shrinkWrap: !scrollable,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screen),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.72,
        ),
        itemCount: itemCount,
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SkeletonBox(width: double.infinity, radius: 14)),
            SizedBox(height: 10),
            SkeletonBox.line(height: 13),
            SizedBox(height: 8),
            SkeletonBox.line(width: 70),
          ],
        ),
      ),
    );
  }
}

/// A product page: big image, title, price, paragraph.
class DetailSkeleton extends StatelessWidget {
  const DetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: double.infinity, height: 260, radius: 16),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox.line(height: 18),
            SizedBox(height: 12),
            SkeletonBox.line(width: 120, height: 16),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox.line(),
            SizedBox(height: 8),
            SkeletonBox.line(),
            SizedBox(height: 8),
            SkeletonBox.line(width: 200),
          ],
        ),
      ),
    );
  }
}

/// The consumer Home below its header: banner, category blocks, shop row.
class _HomeSkeletonBody extends StatelessWidget {
  const _HomeSkeletonBody();

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.md);
    return const Shimmer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.9,
              child: SkeletonBox(width: double.infinity, radius: 16),
            ),
            gap,
            SizedBox(
              height: 150,
              child: Row(
                children: [
                  Expanded(child: SkeletonBox(height: 150, radius: 16)),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(child: SkeletonBox(radius: 16)),
                        SizedBox(height: AppSpacing.sm),
                        Expanded(child: SkeletonBox(radius: 16)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            gap,
            SkeletonBox(width: double.infinity, height: 84, radius: 20),
            gap,
            SkeletonBox.line(width: 150, height: 16),
            gap,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _CategoryDot(),
                _CategoryDot(),
                _CategoryDot(),
                _CategoryDot(),
              ],
            ),
            gap,
            SkeletonBox.line(width: 130, height: 16),
            gap,
            Row(
              children: [
                Expanded(child: SkeletonBox(height: 150, radius: 16)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: SkeletonBox(height: 150, radius: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDot extends StatelessWidget {
  const _CategoryDot();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      SkeletonBox(width: 56, height: 56, circle: true),
      SizedBox(height: 6),
      SkeletonBox.line(width: 44, height: 10),
    ],
  );
}

/// The consumer Home below its header: banner, category blocks, shop row.
/// Clipped by a short parent instead of overflowing.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) =>
      const _TopClipped(child: _HomeSkeletonBody());
}

/// In a bounded parent the child is clipped at the bottom; in an unbounded
/// sliver it just takes its natural height.
class _TopClipped extends StatelessWidget {
  final Widget child;

  const _TopClipped({required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => constraints.hasBoundedHeight
        ? ClipRect(
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: child,
            ),
          )
        : child,
  );
}
