import 'package:dio/dio.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/wishlist/data/wishlist_repository.dart';
import 'package:nukkad_mart/consumer/features/wishlist/domain/wishlist.dart';

class ApiWishlistRepository implements WishlistRepository {
  final Dio _dio;

  ApiWishlistRepository(this._dio);

  @override
  Future<WishlistData> getWishlist() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/wishlist');
      final data = res.data?['data'] as Map<String, dynamic>?;
      return WishlistData.fromJson(data);
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<Set<String>> getIds() async {
    final wishlist = await getWishlist();
    return wishlist.productIds;
  }

  @override
  Future<void> add(String productId, {bool clearPrevious = false}) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/wishlist/$productId',
        data: clearPrevious ? {'clearPrevious': true} : null,
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map<String, dynamic> && data['code'] == 'DIFFERENT_SHOP') {
        throw DifferentShopWishlistException.fromJson(data, productId);
      }
      throw apiError(e);
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> remove(String productId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/wishlist/$productId');
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> clearWishlist() async {
    try {
      await _dio.delete<Map<String, dynamic>>('/wishlist');
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> sendInquiryFromWishlist({
    required String name,
    required String phone,
    required String city,
    required String message,
    List<String>? productIds,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        'name': name,
        'phone': phone,
        'city': city,
        'message': message,
      };

      if (productIds != null && productIds.isNotEmpty) {
        payload['productIds'] = productIds;
      } else {
        payload['fromWishlist'] = true;
      }

      await _dio.post<Map<String, dynamic>>('/inquiries', data: payload);
    } catch (e) {
      throw apiError(e);
    }
  }
}
