import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/network/api_error.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/core/session/session_providers.dart';

/// Custom enquiries (shared by both dashboards; the token decides the view:
/// a consumer lists the ones they sent, a shopkeeper the ones routed to the
/// shop).
abstract class CustomEnquiryRepository {
  Future<List<CustomEnquiry>> list();

  /// Posts a request. Image and video are optional and uploaded together.
  Future<CustomEnquiryResult> create({
    required String categoryId,
    String? subcategoryId,
    required String message,
    String? imagePath,
    String? videoPath,
    void Function(double progress)? onProgress,
  });

  /// Shopkeeper: `open` -> `responded` -> `closed`.
  Future<void> updateStatus(String id, CustomEnquiryStatus status);

  /// Consumer: deletes their own enquiry.
  Future<void> delete(String id);
}

/// Real backend:
///  - `GET    /custom-enquiries?page=&limit=`   own (consumer) / matching (shop)
///  - `POST   /custom-enquiries`                multipart: category,
///                                              subcategory, message, image, video
///  - `PUT    /custom-enquiries/:id/status`     `{status: open|responded|closed}`
///  - `DELETE /custom-enquiries/:id`
class ApiCustomEnquiryRepository implements CustomEnquiryRepository {
  final Dio _dio;

  const ApiCustomEnquiryRepository(this._dio);

  @override
  Future<List<CustomEnquiry>> list() async {
    final all = <CustomEnquiry>[];
    var page = 1;
    var pages = 1;
    try {
      do {
        final res = await _dio.get<Map<String, dynamic>>(
          '/custom-enquiries',
          queryParameters: {'page': page, 'limit': 20},
        );
        final data = res.data?['data'];
        final list = data is Map
            ? (data['customEnquiries'] as List? ?? const [])
            : const [];
        for (final j in list.whereType<Map>()) {
          // One malformed entry must not hide the others.
          try {
            all.add(CustomEnquiry.fromApi(Map<String, dynamic>.from(j)));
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
  Future<CustomEnquiryResult> create({
    required String categoryId,
    String? subcategoryId,
    required String message,
    String? imagePath,
    String? videoPath,
    void Function(double progress)? onProgress,
  }) async {
    try {
      Future<MultipartFile> file(String p) =>
          MultipartFile.fromFile(p, filename: p.split(RegExp(r'[\\/]')).last);
      final form = FormData.fromMap({
        'category': categoryId,
        if (subcategoryId != null && subcategoryId.isNotEmpty)
          'subcategory': subcategoryId,
        'message': message.trim(),
        if (imagePath != null) 'image': await file(imagePath),
        if (videoPath != null) 'video': await file(videoPath),
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/custom-enquiries',
        data: form,
        // A video is big and the server stores it before answering.
        options: Options(
          sendTimeout: const Duration(minutes: 10),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      );
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not send your enquiry.',
        );
      }
      final data = res.data?['data'];
      final json = data is Map ? data['customEnquiry'] : null;
      return CustomEnquiryResult(
        enquiry: json is Map
            ? CustomEnquiry.fromApi(Map<String, dynamic>.from(json))
            : null,
        matchedShops: data is Map
            ? (data['matchedShopsCount'] as num?)?.toInt() ?? 0
            : 0,
      );
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> updateStatus(String id, CustomEnquiryStatus status) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/custom-enquiries/$id/status',
        data: {'status': status.apiValue},
      );
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not update the status.',
        );
      }
    } catch (e) {
      throw apiError(e);
    }
  }

  @override
  Future<void> delete(String id) async {
    try {
      final res = await _dio.delete<Map<String, dynamic>>(
        '/custom-enquiries/$id',
      );
      if (res.data?['success'] == false) {
        throw ApiException(
          res.data?['message']?.toString() ?? 'Could not delete the enquiry.',
        );
      }
    } catch (e) {
      throw apiError(e);
    }
  }
}

/// MOCK — in memory (tests).
class MockCustomEnquiryRepository implements CustomEnquiryRepository {
  final List<CustomEnquiry> store;

  MockCustomEnquiryRepository([List<CustomEnquiry>? seed]) : store = [...?seed];

  @override
  Future<List<CustomEnquiry>> list() async => [...store];

  @override
  Future<CustomEnquiryResult> create({
    required String categoryId,
    String? subcategoryId,
    required String message,
    String? imagePath,
    String? videoPath,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(1);
    final e = CustomEnquiry(
      id: 'ce${store.length + 1}',
      categoryId: categoryId,
      categoryName: 'Category',
      subcategoryId: subcategoryId,
      message: message,
      createdAt: DateTime.now(),
    );
    store.insert(0, e);
    return CustomEnquiryResult(enquiry: e, matchedShops: 1);
  }

  @override
  Future<void> updateStatus(String id, CustomEnquiryStatus status) async {
    final i = store.indexWhere((e) => e.id == id);
    if (i != -1) store[i] = store[i].copyWith(status: status);
  }

  @override
  Future<void> delete(String id) async => store.removeWhere((e) => e.id == id);
}

/// Re-created after any login / logout: the token decides which enquiries
/// the API returns.
final customEnquiryRepositoryProvider = Provider<CustomEnquiryRepository>((
  ref,
) {
  ref.watch(sessionEpochProvider);
  return ApiCustomEnquiryRepository(ref.watch(dioProvider));
});
