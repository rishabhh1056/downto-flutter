import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/consumer/features/reels/data/reel_repository.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/pages/reels_page.dart';
import 'package:nukkad_mart/consumer/features/reels/presentation/providers/reel_providers.dart';

void main() {
  testWidgets('Reels page shows close button and shop details overlay', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reelRepositoryProvider.overrideWith(
            (ref) => const MockReelRepository(),
          ),
        ],
        child: const MaterialApp(home: ReelsPage()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
    expect(find.text('Vastra Ethnic House'), findsOneWidget);
    expect(find.text('Visit shop'), findsOneWidget);
  });

  testWidgets('Shop reels show only that shop and no "Visit shop" link', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 860));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reelRepositoryProvider.overrideWith(
            (ref) => const MockReelRepository(),
          ),
        ],
        child: const MaterialApp(home: ReelsPage(vendorId: 'v_balaji')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Title + overlay both name the shop; other shops never appear.
    expect(find.text('Shree Balaji Electronics'), findsNWidgets(2));
    expect(find.text('Vastra Ethnic House'), findsNothing);
    expect(find.text('Visit shop'), findsNothing);
  });

  test('Vendor reels repository filters by shop', () async {
    final reels = await const MockReelRepository().getVendorReels('v_balaji');
    expect(reels.length, 3);
    expect(reels.every((r) => r.vendorId == 'v_balaji'), isTrue);
  });
}
