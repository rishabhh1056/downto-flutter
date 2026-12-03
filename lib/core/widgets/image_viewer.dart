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
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      transitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) => ImageViewerPage(url: url, title: title),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
}

class ImageViewerPage extends StatelessWidget {
  final String url;
  final String? title;

  const ImageViewerPage({super.key, required this.url, this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      // expand: otherwise the Stack shrinks to the small top bar and the image
      // only gets that strip.
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The image is given the WHOLE screen and scaled to fit it (small
          // images are enlarged), centred; pinch to zoom further.
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) => InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: SizedBox(
                  width: constraints.maxWidth,
                  height: constraints.maxHeight,
                  child: AppNetworkImage(
                    url: url,
                    fit: BoxFit.contain,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                  ),
                ),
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
                    if (title != null) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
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
