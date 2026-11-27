import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_demo_data.dart';

/// Enquiries received by the shop. The API version will fetch leads for the
/// logged-in vendor and push status changes to the server.
abstract class ShopInquiryRepository {
  Future<List<ShopInquiry>> getInquiries();
  Future<ShopInquiry> updateStatus(String id, ShopInquiryStatus status);
}

/// MOCK — in-memory demo enquiries for the shop's demo products.
class MockShopInquiryRepository implements ShopInquiryRepository {
  final List<ShopInquiry> _store;

  MockShopInquiryRepository({required String categoryId})
    : _store = ShopkeeperDemoData.inquiriesFor(
        ShopkeeperDemoData.productsFor(categoryId),
      );

  @override
  Future<List<ShopInquiry>> getInquiries() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [..._store]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ShopInquiry> updateStatus(String id, ShopInquiryStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final i = _store.indexWhere((e) => e.id == id);
    if (i == -1) throw StateError('Inquiry $id not found');
    return _store[i] = _store[i].copyWith(status: status);
  }
}
