import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/shopkeeper/features/account/presentation/providers/shop_account_provider.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/data/shop_inquiry_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';

final shopInquiryRepositoryProvider = Provider<ShopInquiryRepository>((ref) {
  final key = ref.watch(
    shopAccountProvider.select((a) => (a?.id, a?.categoryId)),
  );
  return MockShopInquiryRepository(categoryId: key.$2 ?? '');
});

class ShopInquiriesNotifier extends AsyncNotifier<List<ShopInquiry>> {
  @override
  Future<List<ShopInquiry>> build() =>
      ref.watch(shopInquiryRepositoryProvider).getInquiries();

  Future<void> updateStatus(String id, ShopInquiryStatus status) async {
    final updated = await ref
        .read(shopInquiryRepositoryProvider)
        .updateStatus(id, status);
    state = AsyncData([
      for (final e in state.value ?? const <ShopInquiry>[])
        e.id == id ? updated : e,
    ]);
  }
}

final shopInquiriesProvider =
    AsyncNotifierProvider<ShopInquiriesNotifier, List<ShopInquiry>>(
      ShopInquiriesNotifier.new,
    );

final newShopInquiryCountProvider = Provider<int>((ref) {
  final list = ref.watch(shopInquiriesProvider).value ?? const <ShopInquiry>[];
  return list.where((e) => e.status == ShopInquiryStatus.newInquiry).length;
});
