import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:waypoint/features/location/data/location_service.dart';

/// Provides the device location service.
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});
