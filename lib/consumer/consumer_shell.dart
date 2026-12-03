import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/consumer/features/wishlist/presentation/providers/wishlist_provider.dart';
import 'package:nukkad_mart/core/widgets/app_floating_nav_bar.dart';
import 'package:nukkad_mart/core/widgets/double_back_to_exit.dart';
import 'package:nukkad_mart/core/widgets/location_gate.dart';

/// Consumer dashboard shell: keeps each tab's stack alive and shows the
/// floating bottom navigation. Tab order must match the branches in
/// consumer_routes.dart.
class ConsumerShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ConsumerShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlistCount = ref.watch(wishlistCountProvider);

    // Back on a tab asks twice before closing the app.
    // Nearby shops, distances and directions need location: without it the
    // user only sees the permission screen (no way to skip).
    return DoubleBackToExit(
      child: LocationGate(
        child: Scaffold(
          body: navigationShell,
          bottomNavigationBar: AppFloatingNavBar(
            currentIndex: navigationShell.currentIndex,
            onTap: (i) => navigationShell.goBranch(
              i,
              initialLocation: i == navigationShell.currentIndex,
            ),
            items: [
              const AppNavItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Home',
              ),
              const AppNavItem(
                icon: Icons.grid_view_outlined,
                selectedIcon: Icons.grid_view_rounded,
                label: 'Categories',
              ),
              AppNavItem(
                icon: Icons.favorite_border_rounded,
                selectedIcon: Icons.favorite_rounded,
                label: 'Wishlist',
                badgeCount: wishlistCount,
              ),
              const AppNavItem(
                icon: Icons.forum_outlined,
                selectedIcon: Icons.forum_rounded,
                label: 'Inquiries',
              ),
              const AppNavItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
