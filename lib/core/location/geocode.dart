import 'package:geocoding/geocoding.dart';
import 'package:nukkad_mart/core/location/distance.dart';

/// Looks up the map position of a postal [address] with the phone's own
/// geocoder. Best effort: null when nothing is found, the phone has no
/// geocoder, or it is offline.
Future<GeoPoint?> geocodeAddress(String address) async {
  if (address.trim().isEmpty) return null;
  try {
    final found = await Geocoding()
        .locationFromAddress(address)
        .timeout(const Duration(seconds: 8));
    if (found.isEmpty) return null;
    return (lat: found.first.latitude, lng: found.first.longitude);
  } catch (_) {
    return null;
  }
}
