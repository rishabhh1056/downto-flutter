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
    final product = await _products.getProductById(request.productId);
    final vendor = await _vendors.getVendorById(request.vendorId);
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final inquiry = Inquiry(
      id: 'inq_${DateTime.now().millisecondsSinceEpoch}',
      productId: request.productId,
      productName: product?.name ?? 'Product',
      productImage: product?.primaryImage ?? '',
      productPrice: product?.price ?? 0,
      vendorId: request.vendorId,
      vendorName: vendor?.shopName ?? product?.vendorName ?? 'Vendor',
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
