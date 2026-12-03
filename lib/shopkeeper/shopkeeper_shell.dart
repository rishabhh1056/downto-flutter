import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nukkad_mart/core/widgets/app_floating_nav_bar.dart';
import 'package:nukkad_mart/core/widgets/double_back_to_exit.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_inquiry_providers.dart';

/// Shopkeeper dashboard shell. Tab order must match the branches in
/// shopkeeper_routes.dart.
class ShopkeeperShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const ShopkeeperShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newInquiries = ref.watch(newShopInquiryCountProvider);

    // Back on a tab asks twice before closing the app.
    return DoubleBackToExit(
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
              icon: Icons.space_dashboard_outlined,
              selectedIcon: Icons.space_dashboard_rounded,
              label: 'Dashboard',
            ),
            const AppNavItem(
              icon: Icons.inventory_2_outlined,
              selectedIcon: Icons.inventory_2_rounded,
              label: 'Products',
            ),
            AppNavItem(
              icon: Icons.forum_outlined,
              selectedIcon: Icons.forum_rounded,
              label: 'Inquiries',
              badgeCount: newInquiries,
            ),
            const AppNavItem(
              icon: Icons.storefront_outlined,
              selectedIcon: Icons.storefront_rounded,
              label: 'My Shop',
            ),
          ],
        ),
      ),
    );
  }
}
