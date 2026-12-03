import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';

/// Opens [url] full screen: pinch to zoom, drag to move, tap the cross (or the
/// back button) to close. Does nothing when [url] is empty.
Future<void> showImageViewer(
  BuildContext context,
  String? url, {
  String? title,
}) async {
  if (url == null || url.isEmpty) return;
  await showImageGallery(context, [url], title: title);
}

/// Opens [urls] full screen as a gallery: swipe left / right between the
/// images (a "2 / 4" counter shows where you are), pinch to zoom each one.
/// Starts at [initialIndex]. Does nothing for an empty list.
Future<void> showImageGallery(
  BuildContext context,
  List<String> urls, {
  int initialIndex = 0,
  String? title,
}) async {
  final list = [
    for (final u in urls)
      if (u.isNotEmpty) u,
  ];
  if (list.isEmpty) return;
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => ImageViewerPage(
        urls: list,
        initialIndex: initialIndex.clamp(0, list.length - 1),
        title: title,
      ),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class ImageViewerPage extends StatefulWidget {
  /// Either one [url] or several [urls].
  final String? url;
  final List<String>? urls;
  final int initialIndex;
  final String? title;

  const ImageViewerPage({
    super.key,
    this.url,
    this.urls,
    this.initialIndex = 0,
    this.title,
  }) : assert(url != null || urls != null);

  List<String> get _all => urls ?? [url!];

  @override
  State<ImageViewerPage> createState() => _ImageViewerPageState();
}

class _ImageViewerPageState extends State<ImageViewerPage> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;

  /// While an image is zoomed in, dragging moves the image instead of
  /// switching to the next one.
  bool _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = widget._all;
    return Scaffold(
      backgroundColor: Colors.black,
      // expand: otherwise the Stack shrinks to the small top bar and the image
      // only gets that strip.
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: _pages,
              itemCount: all.length,
              physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => _ZoomableImage(
                key: ValueKey(all[i]),
                url: all[i],
                onZoomChanged: (z) {
                  if (z != _zoomed) setState(() => _zoomed = z);
                },
              ),
            ),
          ),
          // Pinned to the top (a bare SafeArea would fill the expanded Stack and
          // centre the buttons vertically).
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    IconButton.filled(
                      tooltip: 'Close',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white24,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                    if (widget.title != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ] else
                      const Spacer(),
                    if (all.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        child: Text(
                          '${_index + 1} / ${all.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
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
    );
  }
}

/// One image given the WHOLE screen, scaled to fit and centred; pinch to
/// zoom further.
class _ZoomableImage extends StatefulWidget {
  final String url;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableImage({
    super.key,
    required this.url,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _controller = TransformationController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      widget.onZoomChanged(_controller.value.getMaxScaleOnAxis() > 1.01);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => InteractiveViewer(
        transformationController: _controller,
        minScale: 1,
        maxScale: 5,
        child: SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: AppNetworkImage(
            url: widget.url,
            fit: BoxFit.contain,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
          ),
        ),
      ),
    );
  }
}
