import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:nukkad_mart/core/location/distance.dart';

/// Where the device stands on location access.
enum LocationStatus {
  /// Allowed and the device location is on: distances work.
  granted,

  /// Not allowed yet (or refused once): the app can ask again.
  denied,

  /// Refused with "don't ask again": only the app settings can fix it.
  deniedForever,

  /// Permission is fine but the phone's location (GPS) switch is off.
  serviceOff,

  /// Could not be determined (no location support on this platform): the
  /// app must not block the user because of it.
  unknown,
}

/// Thin wrapper over the platform so the rules are testable.
class LocationService {
  const LocationService();

  Future<LocationStatus> check() async {
    try {
      final permission = await Geolocator.checkPermission();
      return await _fromPermission(permission);
    } catch (_) {
      return LocationStatus.unknown;
    }
  }

  /// Shows the system permission dialog (when it can) and returns the result.
  Future<LocationStatus> request() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return await _fromPermission(permission);
    } catch (_) {
      return LocationStatus.unknown;
    }
  }

  Future<LocationStatus> _fromPermission(LocationPermission p) async {
    switch (p) {
      case LocationPermission.denied:
        return LocationStatus.denied;
      case LocationPermission.deniedForever:
        return LocationStatus.deniedForever;
      case LocationPermission.unableToDetermine:
        return LocationStatus.unknown;
      case LocationPermission.whileInUse || LocationPermission.always:
        return await Geolocator.isLocationServiceEnabled()
            ? LocationStatus.granted
            : LocationStatus.serviceOff;
    }
  }

  /// The device's current position (best effort), or null.
  Future<GeoPoint?> currentPoint() async {
    try {
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }
      return position == null
          ? null
          : (lat: position.latitude, lng: position.longitude);
    } catch (_) {
      return null;
    }
  }

  /// App settings page (to allow a permission refused with "don't ask again").
  Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {}
  }

  /// The phone's location switch.
  Future<void> openLocationSettings() async {
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);

/// Current location access state. Call [refresh] when the app comes back
/// from the settings, [request] to show the permission dialog.
class LocationStatusNotifier extends AsyncNotifier<LocationStatus> {
  @override
  Future<LocationStatus> build() => ref.read(locationServiceProvider).check();

  Future<void> refresh() async {
    state = AsyncData(await ref.read(locationServiceProvider).check());
  }

  Future<void> request() async {
    state = AsyncData(await ref.read(locationServiceProvider).request());
  }
}

final locationStatusProvider =
    AsyncNotifierProvider<LocationStatusNotifier, LocationStatus>(
      LocationStatusNotifier.new,
    );
