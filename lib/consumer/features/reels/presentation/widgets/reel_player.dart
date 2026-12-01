import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/reels/domain/reel.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';
import 'package:nukkad_mart/core/theme/app_colors.dart';
import 'package:nukkad_mart/core/theme/app_spacing.dart';
import 'package:nukkad_mart/core/theme/app_text_styles.dart';
import 'package:nukkad_mart/core/utils/formatters.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/initials_avatar.dart';
import 'package:video_player/video_player.dart';

/// One full-screen reel. Plays only while [active]; tap toggles pause.
/// Bottom-left shows the shop (tap -> shop profile) and the featured product.
class ReelPlayer extends StatefulWidget {
  final Reel reel;
  final bool active;

  /// Opened from the shop page: hide "Visit shop" and go back on shop tap.
  final bool inShopView;

  const ReelPlayer({
    super.key,
    required this.reel,
    required this.active,
    this.inShopView = false,
  });

  @override
  State<ReelPlayer> createState() => _ReelPlayerState();
}

class _ReelPlayerState extends State<ReelPlayer> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;
  bool _pausedByUser = false;

  // Browsers block autoplay with sound, so web starts muted.
  bool _muted = kIsWeb;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse(widget.reel.videoUrl),
    );
    _controller
        .initialize()
        .then((_) {
          if (!mounted) return;
          _controller
            ..setLooping(true)
            ..setVolume(_muted ? 0 : 1);
          setState(() => _ready = true);
          _sync();
        })
        .catchError((Object error) {
          debugPrint('Reel ${widget.reel.id} failed to load: $error');
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void didUpdateWidget(covariant ReelPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _pausedByUser = false;
      if (!widget.active && _ready) _controller.seekTo(Duration.zero);
      _sync();
    }
  }

  void _sync() {
    if (!_ready) return;
    if (widget.active && !_pausedByUser) {
      _controller.play();
    } else {
      _controller.pause();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (!_ready) return;
    setState(() => _pausedByUser = !_pausedByUser);
    _sync();
  }

  void _toggleMute() {
    setState(() => _muted = !_muted);
    if (_ready) _controller.setVolume(_muted ? 0 : 1);
  }

  /// Pause while another screen is open, resume when the user comes back.
  Future<void> _openRoute(String location) async {
    if (_ready) await _controller.pause();
    if (!mounted) return;
    await context.push(location);
    if (mounted) _sync();
  }

  @override
  Widget build(BuildContext context) {
    final reel = widget.reel;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Poster (visible until the video is ready, or if it fails)
        AppNetworkImage(
          url: reel.posterUrl,
          fallbackIcon: Icons.movie_outlined,
        ),

        if (_ready)
          GestureDetector(
            onTap: _togglePlay,
            child: FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ),
          )
        else
          GestureDetector(
            onTap: _togglePlay,
            child: const ColoredBox(color: Colors.transparent),
          ),

        // Readability gradients
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x66000000),
                  Colors.transparent,
                  Colors.transparent,
                  Color(0xCC000000),
                ],
                stops: [0, 0.18, 0.55, 1],
              ),
            ),
          ),
        ),

        if (!_ready && !_failed)
          const Center(
            child: SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
          ),
        if (_failed)
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.scrim,
                borderRadius: AppRadius.pillAll,
              ),
              child: Text(
                'Video unavailable',
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
              ),
            ),
          ),
        if (_ready && _pausedByUser)
          const IgnorePointer(
            child: Center(
              child: Icon(
                Icons.play_arrow_rounded,
                size: 84,
                color: Colors.white70,
              ),
            ),
          ),

        // Bottom: shop details + product + mute
        Positioned(
          left: AppSpacing.screen,
          right: AppSpacing.screen,
          bottom: AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _ReelInfo(
                  reel: reel,
                  showVisitShop: !widget.inShopView,
                  onShopTap: widget.inShopView
                      ? () => context.pop()
                      : () => _openRoute(AppRoutes.vendor(reel.vendorId)),
                  onProductTap: reel.productId == null
                      ? null
                      : () => _openRoute(
                          AppRoutes.productDetail(reel.productId!),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              _CircleButton(
                icon: _muted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                tooltip: _muted ? 'Unmute' : 'Mute',
                onTap: _toggleMute,
              ),
            ],
          ),
        ),

        if (_ready)
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom,
            child: VideoProgressIndicator(
              _controller,
              allowScrubbing: false,
              padding: EdgeInsets.zero,
              colors: VideoProgressColors(
                playedColor: Colors.white,
                bufferedColor: Colors.white.withValues(alpha: 0.35),
                backgroundColor: Colors.white.withValues(alpha: 0.15),
              ),
            ),
          ),
      ],
    );
  }
}

class _ReelInfo extends StatelessWidget {
  final Reel reel;
  final VoidCallback onShopTap;
  final VoidCallback? onProductTap;
  final bool showVisitShop;

  const _ReelInfo({
    required this.reel,
    required this.onShopTap,
    this.onProductTap,
    this.showVisitShop = true,
  });

  @override
  Widget build(BuildContext context) {
    final white70 = Colors.white.withValues(alpha: 0.8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Shop — tap opens the shop profile
        Semantics(
          button: true,
          label: 'Open ${reel.vendorName}',
          child: GestureDetector(
            onTap: onShopTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InitialsAvatar(name: reel.vendorName, size: 42, bordered: true),
                const SizedBox(width: AppSpacing.sm + 2),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              reel.vendorName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.titleSmall.copyWith(
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          if (reel.vendorVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified_rounded,
                              size: 15,
                              color: Colors.white,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        [
                          reel.vendorCategory,
                          reel.vendorCity,
                        ].where((e) => e.isNotEmpty).join(' · '),
                        style: AppTextStyles.bodySmall.copyWith(color: white70),
                      ),
                    ],
                  ),
                ),
                if (showVisitShop) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.pillAll,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    child: Text(
                      'Visit shop',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (reel.caption.isNotEmpty)
          Text(
            reel.caption,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          ),
        if (reel.likesCount > 0 || reel.views > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              [
                if (reel.likesCount > 0)
                  '${reel.likesCount} ${reel.likesCount == 1 ? 'like' : 'likes'}',
                if (reel.views > 0) '${reel.views} views',
              ].join(' · '),
              style: AppTextStyles.bodySmall.copyWith(color: Colors.white70),
            ),
          ),
        if (onProductTap != null && reel.productName != null) ...[
          const SizedBox(height: AppSpacing.md),
          Material(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: AppRadius.mdAll,
            child: InkWell(
              onTap: onProductTap,
              borderRadius: AppRadius.mdAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_offer_outlined,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        reel.productName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (reel.productPrice != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        Formatters.inr(reel.productPrice!),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.35),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
        ),
      ),
    );
  }
}
