import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nukkad_mart/core/widgets/shimmer.dart';
import 'package:nukkad_mart/core/widgets/state_views.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child, {Size? size}) async {
    await tester.binding.setSurfaceSize(size ?? const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
    // The shimmer animates forever: advance time instead of settling.
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.takeException(), isNull);
  }

  testWidgets('LoadingState is a shimmer skeleton, not a spinner', (t) async {
    await show(t, const LoadingState());
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Skeleton layouts fit without overflow', (t) async {
    await show(t, const HomeSkeleton(), size: const Size(360, 640));
    await show(t, const GridSkeleton(), size: const Size(360, 640));
    await show(t, const ShopCardsSkeleton(), size: const Size(360, 640));
    await show(t, const DetailSkeleton(), size: const Size(360, 640));
  });

  testWidgets('List skeleton also works in an unbounded sliver', (t) async {
    await show(
      t,
      const CustomScrollView(
        slivers: [SliverToBoxAdapter(child: ListSkeleton(itemCount: 3))],
      ),
    );
    expect(find.byType(SkeletonBox), findsWidgets);
  });
}
