import 'package:flutter/material.dart';
import 'package:nukkad_mart/core/router/app_routes.dart';

/// The two dashboards that live in this single app.
/// Consumer is the default; each mode owns its own route tree and folder
/// (`lib/consumer/`, `lib/shopkeeper/`).
enum AppMode {
  consumer('Consumer', Icons.shopping_bag_outlined, AppRoutes.home),
  shopkeeper('Shopkeeper', Icons.storefront_outlined, AppRoutes.shopkeeperHome);

  final String label;
  final IconData icon;

  /// Landing route when switching into this mode.
  final String homeRoute;

  const AppMode(this.label, this.icon, this.homeRoute);

  static const AppMode initial = AppMode.consumer;

  /// Mode is derived from the current location, so no extra global state is needed.
  static AppMode fromLocation(String location) =>
      location.startsWith(AppRoutes.shopkeeperPrefix)
      ? AppMode.shopkeeper
      : AppMode.consumer;
}
