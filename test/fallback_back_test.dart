import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/widgets/fallback_back.dart';

/// A screen opened with `go` (nothing below it) must still have a back
/// button, and system back must not close the app.
void main() {
  GoRouter router() => GoRouter(
    initialLocation: '/inner',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('home page')),
      ),
      GoRoute(
        path: '/inner',
        builder: (context, _) => FallbackBackScope(
          fallback: '/home',
          child: Builder(
            builder: (context) => Scaffold(
              appBar: AppBar(leading: fallbackBackButton(context, '/home')),
              body: const Text('inner page'),
            ),
          ),
        ),
      ),
    ],
  );

  testWidgets('App bar back opens the fallback page', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router()));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('System back opens the fallback page', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: router()));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('home page'), findsOneWidget);
  });
}
