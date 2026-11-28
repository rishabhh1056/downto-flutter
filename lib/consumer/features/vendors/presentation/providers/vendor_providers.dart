import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nukkad_mart/core/constants/app_constants.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/api_vendor_repository.dart';
import 'package:nukkad_mart/consumer/features/vendors/data/vendor_repository.dart';
import 'package:nukkad_mart/core/network/dio_provider.dart';
import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';

final vendorRepositoryProvider = Provider<VendorRepository>(
  (ref) => ApiVendorRepository(ShopApi(ref.watch(dioProvider))),
);

final vendorsProvider = FutureProvider<List<Vendor>>(
  (ref) => ref.watch(vendorRepositoryProvider).getVendors(),
);

final featuredVendorsProvider = FutureProvider<List<Vendor>>(
  (ref) => ref.watch(vendorRepositoryProvider).getFeaturedVendors(),
);

final vendorByIdProvider = FutureProvider.family<Vendor?, String>(
  (ref, id) => ref.watch(vendorRepositoryProvider).getVendorById(id),
);

/// Key for [shopsByCategoryProvider] (records have value equality).
typedef ShopQuery = ({String categoryId, String? subcategoryId});

final shopsByCategoryProvider = FutureProvider.family<List<Vendor>, ShopQuery>(
  (ref, q) => ref
      .watch(vendorRepositoryProvider)
      // Location selection is a placeholder; use the header's default city.
      .getVendorsByCategory(
        q.categoryId,
        subcategoryId: q.subcategoryId,
        nearCity: AppConstants.defaultLocation,
      ),
);
