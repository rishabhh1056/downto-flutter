import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/shopkeeper/features/inquiries/domain/shop_inquiry.dart';
import 'package:nukkad_mart/shopkeeper/shopkeeper_demo_data.dart';

/// Enquiries received by the shop.
abstract class ShopInquiryRepository {
  Future<List<ShopInquiry>> getInquiries();

  /// Saves the new status. Returns the inquiry as the server now has it, or
  /// null when the server only confirms (the caller then keeps its own copy).
  Future<ShopInquiry?> updateStatus(String id, ShopInquiryStatus status);
}

/// Real backend (shopkeeper token):
///  - `GET /inquiries?page=&limit=`          enquiries sent to this shop
///  - `PUT /inquiries/:id/status`            `{status: new|contacted|converted}`
class ApiShopInquiryRepository implements ShopInquiryRepository {
  final Dio _dio;

  const ApiShopInquiryRepository(this._dio);

  @override
  Future<List<ShopInquiry>> getInquiries() async {
    final all = <ShopInquiry>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/inquiries',
          queryParameters: {'page': page, 'limit': 50},
        );
        final data = res.data?['data'];
        final list = data is Map
            ? (data['inquiries'] as List? ?? const [])
            : (data is List ? data : const []);
        for (final j in list.whereType<Map>()) {
          // One malformed entry must not hide the others.
          try {
            all.add(ShopInquiry.fromApi(Map<String, dynamic>.from(j)));
          } catch (_) {}
        }
        pages = data is Map
            ? (data['pagination']?['pages'] as num?)?.toInt() ?? 1
            : 1;
        page++;
      } while (page <= pages && page <= 20);
    } catch (e) {
      throw apiError(e);
    }
    return all..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<ShopInquiry?> updateStatus(String id, ShopInquiryStatus status) async {
    if (!ShopInquiryStatus.selectable.contains(status)) {
      throw const ApiException('This status cannot be set.');
    }
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/inquiries/$id/status',
        data: {'status': status.apiValue},
      );
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not update the status.',
        );
      }
      final data = res.data?['data'];
      final json = data is Map ? (data['inquiry'] ?? data) : null;
      if (json is Map && json['_id'] != null) {
        return ShopInquiry.fromApi(Map<String, dynamic>.from(json));
      }
      return null;
    } catch (e) {
      throw apiError(e);
    }
  }
}

/// MOCK — in-memory demo enquiries for the shop's demo products (tests).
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
  Future<ShopInquiry?> updateStatus(String id, ShopInquiryStatus status) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final i = _store.indexWhere((e) => e.id == id);
    if (i == -1) throw StateError('Inquiry $id not found');
    return _store[i] = _store[i].copyWith(status: status);
  }
}
