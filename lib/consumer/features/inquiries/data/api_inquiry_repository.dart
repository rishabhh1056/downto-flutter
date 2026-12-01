import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/data/inquiry_repository.dart';
import 'package:nukkad_mart/consumer/features/inquiries/domain/inquiry.dart';

class ApiInquiryRepository implements InquiryRepository {
  final Dio _dio;

  ApiInquiryRepository(this._dio);

  @override
  Future<List<Inquiry>> getMyInquiries() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/inquiries');
      final rawData = res.data?['data'];
      List listJson = const [];
      if (rawData is List) {
        listJson = rawData;
      } else if (rawData is Map<String, dynamic>) {
        listJson =
            rawData['inquiries'] as List? ??
            rawData['items'] as List? ??
            const [];
      }
      return listJson
          .map((e) => Inquiry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<Inquiry?> getInquiryById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/inquiries/$id');
      final data = res.data?['data'];
      final inqJson = data is Map<String, dynamic>
          ? (data['inquiry'] as Map<String, dynamic>? ?? data)
          : null;
      if (inqJson == null) return null;
      return Inquiry.fromJson(inqJson);
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<Inquiry> submitInquiry(InquiryRequest request) async {
    try {
      final productIds = request.items.isNotEmpty
          ? request.items
                .map((i) => i.productId)
                .where((id) => id.isNotEmpty)
                .toList()
          : (request.productId.isNotEmpty ? [request.productId] : <String>[]);

      final payload = {
        if (productIds.isNotEmpty) 'productIds': productIds,
        'name': request.customerName,
        'phone': request.mobile,
        'city': request.city,
        'message': request.message,
      };

      final res = await _dio.post<Map<String, dynamic>>(
        '/inquiries',
        data: payload,
      );

      final data = res.data?['data'];
      final inqJson = data is Map<String, dynamic>
          ? (data['inquiry'] as Map<String, dynamic>? ?? data)
          : null;

      if (inqJson != null) {
        return Inquiry.fromJson(inqJson);
      }

      return Inquiry(
        id: 'inq_${DateTime.now().millisecondsSinceEpoch}',
        productId: request.productId,
        productName: request.vendorName,
        productImage: '',
        productPrice: 0,
        vendorId: request.vendorId,
        vendorName: request.vendorName,
        customerName: request.customerName,
        mobile: request.mobile,
        city: request.city,
        message: request.message,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      throw apiError(e);
    }
  }
}
