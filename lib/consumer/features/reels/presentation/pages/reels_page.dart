import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/providers/reel_providers.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/widgets/reel_player.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';

/// Full-screen vertical reels feed (swipe up / down). Close (X) goes back.
/// With [vendorId], only that shop's reels are shown.
class ReelsPage extends ConsumerStatefulWidget {
  final String? vendorId;

  const ReelsPage({super.key, this.vendorId});

  @override
  ConsumerState<ReelsPage> createState() => _ReelsPageState();
}

class _ReelsPageState extends ConsumerState<ReelsPage> {
  final _pageController = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendorId = widget.vendorId;
    final feed = vendorId == null
        ? ref.watch(reelsFeedProvider)
        : ref.watch(vendorReelsProvider(vendorId));
    final title = vendorId == null
        ? 'Reels'
        : (feed.value?.firstOrNull?.vendorName ?? 'Shop reels');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            Positioned.fill(
              child: feed.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (_, _) => _Message(
                  text: 'Couldn\'t load reels',
                  actionLabel: 'Try again',
                  onAction: () => vendorId == null
                      ? ref.invalidate(reelsFeedProvider)
                      : ref.invalidate(vendorReelsProvider(vendorId)),
                ),
                data: (reels) => reels.isEmpty
                    ? _Message(
                        text: vendorId == null
                            ? 'No reels yet. Shops will post videos here soon.'
                            : 'This shop hasn\'t posted any reels yet.',
                      )
                    : PageView.builder(
                        controller: _pageController,
                        // Allow mouse / trackpad drags too (web & desktop), not only touch.
                        scrollBehavior: ScrollConfiguration.of(context)
                            .copyWith(
                              dragDevices: PointerDeviceKind.values.toSet(),
                            ),
                        scrollDirection: Axis.vertical,
                        itemCount: reels.length,
                        onPageChanged: (i) => setState(() => _current = i),
                        itemBuilder: (_, i) => ReelPlayer(
                          key: ValueKey(reels[i].id),
                          reel: reels[i],
                          active: i == _current,
                          // Already came from the shop page: tapping the shop goes back.
                          inShopView: vendorId != null,
                        ),
                      ),
              ),
            ),

            // Top bar: close + title. Positioned so the Stack keeps full-screen size.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Close',
                        onPressed: _close,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black.withValues(alpha: 0.35),
                        ),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({required this.text, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.movie_outlined, color: Colors.white54, size: 48),
            const SizedBox(height: AppSpacing.md),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
