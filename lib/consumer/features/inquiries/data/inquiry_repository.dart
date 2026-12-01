import 'package:nukkad_mart/consumer/features/products/data/product_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';
import 'inquiry_mock_data.dart';

abstract class InquiryRepository {
  Future<List<Inquiry>> getMyInquiries();
  Future<Inquiry?> getInquiryById(String id);
  Future<Inquiry> submitInquiry(InquiryRequest request);
}

/// Simulates submission in memory — no network call is made.
class MockInquiryRepository implements InquiryRepository {
  final ProductRepository _products;
  final VendorRepository _vendors;
  final List<Inquiry> _store = InquiryMockData.seed();

  MockInquiryRepository(this._products, this._vendors);

  @override
  Future<List<Inquiry>> getMyInquiries() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [..._store]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<Inquiry?> getInquiryById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    for (final i in _store) {
      if (i.id == id) return i;
    }
    return null;
  }

  @override
  Future<Inquiry> submitInquiry(InquiryRequest request) async {
    // Product / vendor snapshot is resolved server-side in the real API.
    final items = request.items;
    final product = items.isEmpty
        ? await _products.getProductById(request.productId)
        : null;
    final vendor = await _vendors.getVendorById(request.vendorId);
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final first = items.isEmpty ? null : items.first;
    final inquiry = Inquiry(
      // Microseconds keep ids unique when several shops are sent together.
      id: 'inq_${DateTime.now().microsecondsSinceEpoch}',
      productId: request.productId,
      productName: first == null
          ? (product?.name ?? 'Product')
          : items.length == 1
          ? first.name
          : '${first.name} +${items.length - 1} more',
      productImage: first?.image ?? product?.primaryImage ?? '',
      productPrice: first == null
          ? (product?.price ?? 0)
          : items.fold<double>(0, (s, i) => s + i.price * i.quantity),
      items: items,
      vendorId: request.vendorId,
      vendorName: vendor?.shopName ?? product?.vendorName ?? request.vendorName,
      customerName: request.customerName,
      mobile: request.mobile,
      city: request.city,
      message: request.message,
      createdAt: DateTime.now(),
    );
    _store.insert(0, inquiry);
    return inquiry;
  }
}
