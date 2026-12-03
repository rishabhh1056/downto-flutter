import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_repository.dart';

/// Custom enquiries routed to this shop (the server matches them with the
/// categories / subcategories of the shop's products).
class ShopCustomEnquiriesNotifier extends AsyncNotifier<List<CustomEnquiry>> {
  @override
  Future<List<CustomEnquiry>> build() =>
      ref.watch(customEnquiryRepositoryProvider).list();

  /// Saves the status on the server, then updates the list.
  Future<void> updateStatus(String id, CustomEnquiryStatus status) async {
    await ref.read(customEnquiryRepositoryProvider).updateStatus(id, status);
    state = AsyncData([
      for (final e in state.value ?? const <CustomEnquiry>[])
        e.id == id ? e.copyWith(status: status) : e,
    ]);
  }
}

final shopCustomEnquiriesProvider =
    AsyncNotifierProvider<ShopCustomEnquiriesNotifier, List<CustomEnquiry>>(
      ShopCustomEnquiriesNotifier.new,
    );

/// Custom enquiries still waiting for the shop (badge / highlight).
final openCustomEnquiryCountProvider = Provider<int>((ref) {
  final list =
      ref.watch(shopCustomEnquiriesProvider).value ?? const <CustomEnquiry>[];
  return list.where((e) => e.status == CustomEnquiryStatus.open).length;
});
