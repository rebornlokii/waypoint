/// Provider-agnostic mapping contract.
///
/// This is the most important seam in WAYPOINT: the rest of the application
/// depends on these pure-Dart types and this interface, **never** on a specific
/// map SDK. A `MapLibreMapEngine` implements it today; a future `MapboxMapEngine`
/// or custom renderer implements the same contract and is swapped at the
/// composition root.
library;

/// A geographic coordinate.
class LatLng {
  const LatLng(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  String toString() => 'LatLng($latitude, $longitude)';
}

/// A desired camera position.
class CameraTarget {
  const CameraTarget({
    required this.center,
    required this.zoom,
    this.bearing = 0,
    this.pitch = 0,
  });

  final LatLng center;
  final double zoom;
  final double bearing;
  final double pitch;
}

/// An axis-aligned geographic rectangle.
class Rectangle {
  const Rectangle({required this.southWest, required this.northEast});

  final LatLng southWest;
  final LatLng northEast;
}

/// A queried map feature (a place, a label, etc.).
class PlaceFeature {
  const PlaceFeature({required this.id, this.name, this.position});

  final String id;
  final String? name;
  final LatLng? position;
}

/// The mapping engine contract.
///
/// Only capabilities that are genuinely implemented are declared here. 3D
/// terrain and 3D buildings are tracked on the roadmap and will be added when
/// the chosen engine supports them — no "pretend" methods.
abstract interface class MapEngine {
  /// Moves the camera immediately.
  Future<void> moveCamera(CameraTarget target);

  /// Animates the camera to [target].
  Future<void> animateCamera(CameraTarget target);

  /// The current camera position.
  CameraTarget get camera;

  /// Queries features within [bounds].
  Future<List<PlaceFeature>> queryFeatures(Rectangle bounds);

  /// Releases engine resources.
  Future<void> dispose();
}
