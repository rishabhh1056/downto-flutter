import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/data/shop_inquiry_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/presentation/providers/shop_custom_enquiry_providers.dart';

/// Inquiries of the signed-in shop (the server finds the shop from the
/// shopkeeper token). Re-created after any login / logout.
final shopInquiryRepositoryProvider = Provider<ShopInquiryRepository>((ref) {
  ref.watch(sessionEpochProvider);
  return ApiShopInquiryRepository(ref.watch(dioProvider));
});

class ShopInquiriesNotifier extends AsyncNotifier<List<ShopInquiry>> {
  @override
  Future<List<ShopInquiry>> build() =>
      ref.watch(shopInquiryRepositoryProvider).getInquiries();

  /// Saves the status on the server, then updates the list.
  Future<void> updateStatus(String id, ShopInquiryStatus status) async {
    final fromServer = await ref
        .read(shopInquiryRepositoryProvider)
        .updateStatus(id, status);
    state = AsyncData([
      for (final e in state.value ?? const <ShopInquiry>[])
        e.id == id ? (fromServer ?? e.copyWith(status: status)) : e,
    ]);
  }
}

final shopInquiriesProvider =
    AsyncNotifierProvider<ShopInquiriesNotifier, List<ShopInquiry>>(
      ShopInquiriesNotifier.new,
    );

/// New product inquiries + open custom enquiries (tab badge).
final newShopInquiryCountProvider = Provider<int>((ref) {
  final list = ref.watch(shopInquiriesProvider).value ?? const <ShopInquiry>[];
  final normal = list
      .where((e) => e.status == ShopInquiryStatus.newInquiry)
      .length;
  return normal + ref.watch(openCustomEnquiryCountProvider);
});
