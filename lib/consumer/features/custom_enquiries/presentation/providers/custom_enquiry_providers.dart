import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry.dart';
import 'package:nukkad_mart/core/custom_enquiry/custom_enquiry_repository.dart';

/// The signed-in customer's own custom enquiries.
class MyCustomEnquiriesNotifier extends AsyncNotifier<List<CustomEnquiry>> {
  @override
  Future<List<CustomEnquiry>> build() =>
      ref.watch(customEnquiryRepositoryProvider).list();

  /// Posts a request; the list is reloaded so it shows what was stored.
  Future<CustomEnquiryResult> create({
    required String categoryId,
    String? subcategoryId,
    required String message,
    String? imagePath,
    String? videoPath,
    void Function(double progress)? onProgress,
  }) async {
    final result = await ref
        .read(customEnquiryRepositoryProvider)
        .create(
          categoryId: categoryId,
          subcategoryId: subcategoryId,
          message: message,
          imagePath: imagePath,
          videoPath: videoPath,
          onProgress: onProgress,
        );
    ref.invalidateSelf();
    return result;
  }

  Future<void> delete(String id) async {
    await ref.read(customEnquiryRepositoryProvider).delete(id);
    state = AsyncData([
      for (final e in state.value ?? const <CustomEnquiry>[])
        if (e.id != id) e,
    ]);
  }
}

final myCustomEnquiriesProvider =
    AsyncNotifierProvider<MyCustomEnquiriesNotifier, List<CustomEnquiry>>(
      MyCustomEnquiriesNotifier.new,
    );
