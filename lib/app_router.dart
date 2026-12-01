import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/consumer_routes.dart';
import 'package:nukkad_mart/core/router/app_mode.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/core/widgets/placeholder_page.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Single router for the app. Each dashboard contributes its own route list:
///   - lib/consumer/consumer_routes.dart     (default)
///   - lib/shopkeeper/shopkeeper_routes.dart
/// The Consumer / Shopkeeper toggle simply navigates between their home routes.
///
/// Access rules run in [redirect]: first sign-in + role sessions (whole app),
/// then shopkeeper access (registered shop vs onboarding).
final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-run the access rules when a session ends abnormally (token rejected).
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionResetProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refresh,
    initialLocation: AppMode.initial.homeRoute,
    // Each dashboard owns its access rules; sign-in is checked first.
    redirect: (context, state) =>
        consumerAuthRedirect(ref, state) ?? shopkeeperRedirect(ref, state),
    routes: [...consumerRoutes, ...shopkeeperRoutes],
    errorBuilder: (context, state) => const PlaceholderPage(
      title: 'Page not found',

      icon: Icons.link_off_rounded,
      message: 'The page you were looking for does not exist.',
    ),
  );
});
