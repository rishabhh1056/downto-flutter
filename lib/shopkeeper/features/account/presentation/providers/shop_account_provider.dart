import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/account/data/shop_account_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';

final shopAccountRepositoryProvider = Provider<ShopAccountRepository>(
  (ref) => ApiShopAccountRepository(
    ref.watch(dioProvider),
    ref.watch(sharedPreferencesProvider),
  ),
);

/// The registered shop, or null when the user has no shopkeeper account yet.
class ShopAccountNotifier extends Notifier<ShopAccount?> {
  @override
  ShopAccount? build() {
    // Reload after any login / logout (the server shop arrives at login).
    ref.watch(sessionEpochProvider);
    return ref.watch(shopAccountRepositoryProvider).current();
  }

  Future<void> register(
    ShopAccount account, {
    String? aadharCardPath,
    String? panCardPath,
    String? logoPath,
    List<String> bannerPaths = const [],
  }) async {
    state = await ref
        .read(shopAccountRepositoryProvider)
        .register(
          account,
          aadharCardPath: aadharCardPath,
          panCardPath: panCardPath,
          logoPath: logoPath,
          bannerPaths: bannerPaths,
        );
  }

  /// Saves the shop; returns what the server stored (use it to check, e.g.,
  /// that a removed banner is really gone).
  Future<ShopAccount> update(
    ShopAccount account, {
    String? logoPath,
    List<String> bannerPaths = const [],
    List<String> removeBannerUrls = const [],
  }) async {
    final saved = await ref
        .read(shopAccountRepositoryProvider)
        .update(
          account,
          logoPath: logoPath,
          bannerPaths: bannerPaths,
          removeBannerUrls: removeBannerUrls,
        );
    state = saved;
    return saved;
  }

  Future<void> signOut() async {
    await ref.read(shopAccountRepositoryProvider).signOut();
    state = null;
  }
}

final shopAccountProvider = NotifierProvider<ShopAccountNotifier, ShopAccount?>(
  ShopAccountNotifier.new,
);
