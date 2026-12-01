import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nukkad_mart/core/location/distance.dart';
import 'package:nukkad_mart/core/storage/preferences_provider.dart';

/// The user's current position, or null when location is off / denied /
/// unavailable (callers then simply show no distance). Asks for permission
/// once, the first time a distance is needed.
final userLocationProvider = FutureProvider<GeoPoint?>((ref) async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 10),
        ),
      );
    } catch (_) {
      position = await Geolocator.getLastKnownPosition();
    }
    return position == null
        ? null
        : (lat: position.latitude, lng: position.longitude);
  } catch (_) {
    return null; // no plugin / platform error: just no distance
  }
});

/// What is needed to place a shop: the coordinates when the API sends them,
/// else its postal address (geocoded once and cached on the device).
typedef ShopGeoKey = ({String id, String address, double? lat, double? lng});

final shopLocationProvider = FutureProvider.family<GeoPoint?, ShopGeoKey>((
  ref,
  shop,
) async {
  if (shop.lat != null && shop.lng != null) {
    return (lat: shop.lat!, lng: shop.lng!);
  }
  if (shop.address.trim().isEmpty) return null;

  final prefs = ref.read(sharedPreferencesProvider);
  final cacheKey = 'shop_geo_${shop.id}';
  final cached = prefs.getString(cacheKey);
  if (cached != null) {
    final parts = cached.split(',');
    if (parts.length == 2) {
      final lat = double.tryParse(parts[0]);
      final lng = double.tryParse(parts[1]);
      if (lat != null && lng != null) return (lat: lat, lng: lng);
    }
    return null; // earlier lookup found nothing
  }
  try {
    final found = await Geocoding().locationFromAddress(shop.address);
    if (found.isEmpty) {
      await prefs.setString(cacheKey, 'none');
      return null;
    }
    final point = (lat: found.first.latitude, lng: found.first.longitude);
    await prefs.setString(cacheKey, '${point.lat},${point.lng}');
    return point;
  } catch (_) {
    return null; // offline / no geocoder: try again next time
  }
});

/// Distance in metres from the user to a shop, or null when unknown.
final shopDistanceProvider = FutureProvider.family<double?, ShopGeoKey>((
  ref,
  shop,
) async {
  final user = await ref.watch(userLocationProvider.future);
  if (user == null) return null;
  final point = await ref.watch(shopLocationProvider(shop).future);
  return point == null ? null : Distance.meters(user, point);
});
