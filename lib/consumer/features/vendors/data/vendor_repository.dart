import 'package:nukkad_mart/consumer/features/vendors/domain/vendor.dart';
import 'vendor_mock_data.dart';

abstract class VendorRepository {
  Future<List<Vendor>> getVendors();
  Future<List<Vendor>> getFeaturedVendors();

  /// Shops of one category, optionally only those dealing in [subcategoryId],
  /// nearest first. Until real location exists, shops in [nearCity] come
  /// first (then by rating); an API will sort by distance instead.
  Future<List<Vendor>> getVendorsByCategory(
    String categoryId, {
    String? subcategoryId,
    String? nearCity,
  });
  Future<Vendor?> getVendorById(String id);
  Future<List<Vendor>> searchVendors(String query);
}

class MockVendorRepository implements VendorRepository {
  const MockVendorRepository();

  static const _latency = Duration(milliseconds: 250);
  List<Vendor> get _all => VendorMockData.vendors;

  @override
  Future<List<Vendor>> getVendors() async {
    await Future<void>.delayed(_latency);
    return List.unmodifiable(_all);
  }

  @override
  Future<List<Vendor>> getFeaturedVendors() async {
    await Future<void>.delayed(_latency);
    return _all.where((v) => v.isFeatured).toList();
  }

  @override
  Future<List<Vendor>> getVendorsByCategory(
    String categoryId, {
    String? subcategoryId,
    String? nearCity,
  }) async {
    await Future<void>.delayed(_latency);
    final city = nearCity?.toLowerCase();
    int rank(Vendor v) => v.city.toLowerCase() == city ? 0 : 1;
    return _all
        .where(
          (v) =>
              v.categoryId == categoryId &&
              (subcategoryId == null ||
                  v.subcategoryIds.contains(subcategoryId)),
        )
        .toList()
      ..sort((a, b) {
        final byDistance = (a.distanceKm ?? double.infinity).compareTo(
          b.distanceKm ?? double.infinity,
        );
        if (byDistance != 0) return byDistance;
        final byCity = rank(a).compareTo(rank(b));
        return byCity != 0 ? byCity : b.rating.compareTo(a.rating);
      });
  }

  @override
  Future<Vendor?> getVendorById(String id) async {
    await Future<void>.delayed(_latency);
    for (final v in _all) {
      if (v.id == id) return v;
    }
    return null;
  }

  @override
  Future<List<Vendor>> searchVendors(String query) async {
    await Future<void>.delayed(_latency);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _all
        .where(
          (v) =>
              v.shopName.toLowerCase().contains(q) ||
              v.categoryName.toLowerCase().contains(q) ||
              v.city.toLowerCase().contains(q) ||
              v.area.toLowerCase().contains(q),
        )
        .toList();
  }
}
