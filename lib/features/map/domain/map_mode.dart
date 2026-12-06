/// The visual 3D mode the map is rendered in.
enum MapMode {
  /// Google photorealistic 3D tiles + Street View (requires an API key).
  photorealistic,

  /// Clean vector 3D (MapLibre): 3D buildings + hillshade, WAYPOINT styling.
  plain3d,
}

extension MapModeLabel on MapMode {
  String get label => switch (this) {
    MapMode.photorealistic => 'Photorealistic',
    MapMode.plain3d => '3D',
  };
}
