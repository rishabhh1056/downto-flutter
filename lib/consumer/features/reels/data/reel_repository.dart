import 'package:nukkad_mart/consumer/features/reels/data/reel_mock_data.dart';
import 'package:nukkad_mart/consumer/features/reels/domain/reel.dart';

/// Reels feed. An API implementation (paginated feed) will implement this
/// same interface later.
abstract class ReelRepository {
  Future<List<Reel>> getFeed();

  /// Reels posted by one shop (newest first once the API exists).
  Future<List<Reel>> getVendorReels(String vendorId);
}

class MockReelRepository implements ReelRepository {
  const MockReelRepository();

  @override
  Future<List<Reel>> getFeed() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return ReelMockData.reels;
  }

  @override
  Future<List<Reel>> getVendorReels(String vendorId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return ReelMockData.reels.where((r) => r.vendorId == vendorId).toList();
  }
}
