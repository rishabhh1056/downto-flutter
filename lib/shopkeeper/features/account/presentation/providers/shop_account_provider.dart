import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/account/data/shop_account_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/account/domain/shop_account.dart';

final shopAccountRepositoryProvider = Provider<ShopAccountRepository>(
  (ref) => LocalShopAccountRepository(ref.watch(sharedPreferencesProvider)),
);

/// The registered shop, or null when the user has no shopkeeper account yet.
class ShopAccountNotifier extends Notifier<ShopAccount?> {
  @override
  ShopAccount? build() => ref.watch(shopAccountRepositoryProvider).current();

  Future<void> register(ShopAccount account) async {
    state = await ref.read(shopAccountRepositoryProvider).register(account);
  }

  Future<void> update(ShopAccount account) async {
    state = await ref.read(shopAccountRepositoryProvider).update(account);
  }

  Future<void> signOut() async {
    await ref.read(shopAccountRepositoryProvider).signOut();
    state = null;
  }
}

final shopAccountProvider = NotifierProvider<ShopAccountNotifier, ShopAccount?>(
  ShopAccountNotifier.new,
);
