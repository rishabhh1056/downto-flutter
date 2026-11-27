import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/products/presentation/providers/product_providers.dart';
import 'package:nukkad_mart/consumer/features/vendors/presentation/providers/vendor_providers.dart';
import 'package:nukkad_mart/consumer/features/inquiries/data/inquiry_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';

final inquiryRepositoryProvider = Provider<InquiryRepository>(
  (ref) => MockInquiryRepository(
    ref.watch(productRepositoryProvider),
    ref.watch(vendorRepositoryProvider),
  ),
);

/// The customer's inquiries; [submit] adds the new one at the top.
class InquiriesNotifier extends AsyncNotifier<List<Inquiry>> {
  @override
  Future<List<Inquiry>> build() =>
      ref.watch(inquiryRepositoryProvider).getMyInquiries();

  Future<Inquiry> submit(InquiryRequest request) async {
    final created = await ref
        .read(inquiryRepositoryProvider)
        .submitInquiry(request);
    final current = state.value ?? const <Inquiry>[];
    state = AsyncData([created, ...current.where((i) => i.id != created.id)]);
    return created;
  }
}

final inquiriesProvider =
    AsyncNotifierProvider<InquiriesNotifier, List<Inquiry>>(
      InquiriesNotifier.new,
    );

final inquiryByIdProvider = Provider.family<AsyncValue<Inquiry?>, String>((
  ref,
  id,
) {
  return ref.watch(inquiriesProvider).whenData((list) {
    for (final i in list) {
      if (i.id == id) return i;
    }
    return null;
  });
});
