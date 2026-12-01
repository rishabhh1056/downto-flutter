import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/consumer/features/reels/data/api_reel_repository.dart';
import 'package:nukkad_mart/consumer/features/reels/data/reel_repository.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/consumer/features/reels/domain/reel.dart';

final reelRepositoryProvider = Provider<ReelRepository>(
  (ref) => ApiReelRepository(ref.watch(dioProvider)),
);

final reelsFeedProvider = FutureProvider<List<Reel>>(
  (ref) => ref.watch(reelRepositoryProvider).getFeed(),
);

/// Reels of a single shop (shop page -> Reels button).
final vendorReelsProvider = FutureProvider.family<List<Reel>, String>(
  (ref, vendorId) => ref.watch(reelRepositoryProvider).getVendorReels(vendorId),
);
