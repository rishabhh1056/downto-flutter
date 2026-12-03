import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/widgets/app_network_image.dart';
import 'package:nukkad_mart/core/widgets/image_viewer.dart';

void main() {
  testWidgets('Tapping opens the image full screen; close returns', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Column(
              children: [
                TextButton(
                  onPressed: () => showImageViewer(
                    context,
                    'https://x/logo.png',
                    title: 'My Shop',
                  ),
                  child: const Text('open'),
                ),
                TextButton(
                  onPressed: () => showImageViewer(context, ''),
                  child: const Text('open empty'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // No image: nothing opens.
    await tester.tap(find.text('open empty'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewerPage), findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewerPage), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('My Shop'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(ImageViewerPage), findsNothing);
  });

  testWidgets('The image gets the whole screen, centred', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: ImageViewerPage(url: 'https://x/small.png')),
    );
    await tester.pump();
    expect(tester.getSize(find.byType(AppNetworkImage)), const Size(400, 800));
  });

  testWidgets('Close button and title sit at the top, not the centre', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: ImageViewerPage(url: 'https://x/s.png', title: 'My Shop'),
      ),
    );
    await tester.pump();
    expect(
      tester.getTopLeft(find.byIcon(Icons.close_rounded)).dy,
      lessThan(100),
    );
    expect(tester.getTopLeft(find.text('My Shop')).dy, lessThan(100));
    // The image still fills the whole screen.
    expect(tester.getSize(find.byType(AppNetworkImage)), const Size(400, 800));
  });
}
