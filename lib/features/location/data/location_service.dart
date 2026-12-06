import 'package:geolocator/geolocator.dart';

import 'package:waypoint/features/map/domain/map_engine.dart';

/// Thrown when the device location service is off.
class LocationServiceDisabled implements Exception {
  const LocationServiceDisabled();
}

/// Thrown when the user has denied location permission.
class LocationPermissionDenied implements Exception {
  const LocationPermissionDenied();
}

/// Retrieves the device's current position.
abstract interface class LocationService {
  /// Returns the current position, or throws [LocationServiceDisabled] /
  /// [LocationPermissionDenied].
  Future<LatLng> currentPosition();
}

/// [LocationService] backed by `geolocator`.
class GeolocatorLocationService implements LocationService {
  @override
  Future<LatLng> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceDisabled();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDenied();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return LatLng(position.latitude, position.longitude);
  }
}
