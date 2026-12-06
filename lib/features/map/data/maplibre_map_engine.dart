import 'dart:ui' show Rect;

import 'package:maplibre/maplibre.dart';

import 'package:waypoint/features/map/domain/map_engine.dart';

/// [MapEngine] implementation backed by MapLibre GL Native via the `maplibre`
/// package.
///
/// All MapLibre/geobase types are confined to this file; the rest of the app
/// only ever sees the domain types from `map_engine.dart`.
class MapLibreMapEngine implements MapEngine {
  MapLibreMapEngine(this._controller);

  final MapController _controller;

  @override
  CameraTarget get camera {
    final pos = _controller.getCamera();
    return CameraTarget(
      center: LatLng(pos.center.lat, pos.center.lon),
      zoom: pos.zoom,
      bearing: pos.bearing,
      pitch: pos.pitch,
    );
  }

  @override
  Future<void> moveCamera(CameraTarget target) {
    return _controller.moveCamera(_toUpdate(target));
  }

  @override
  Future<void> animateCamera(CameraTarget target) {
    return _controller.animateCamera(_toUpdate(target));
  }

  @override
  Future<List<PlaceFeature>> queryFeatures(Rectangle bounds) async {
    final corners = _controller.toScreenLocations(<Geographic>[
      Geographic(
        lon: bounds.southWest.longitude,
        lat: bounds.southWest.latitude,
      ),
      Geographic(
        lon: bounds.northEast.longitude,
        lat: bounds.northEast.latitude,
      ),
    ]);
    final screenRect = Rect.fromPoints(corners[0], corners[1]);
    final rendered = await _controller.queryRenderedFeatures(
      QueryGeometry.rect(screenRect),
    );

    return rendered
        .map((f) {
          final name = f.properties['name'];
          return PlaceFeature(
            id: '${f.id}',
            name: name is String ? name : null,
          );
        })
        .toList(growable: false);
  }

  @override
  Future<void> dispose() async {
    // The MapController lifecycle is owned by the MapLibreMap widget; nothing
    // extra to release here yet. Reserved for engine-specific teardown.
  }

  CameraUpdate _toUpdate(CameraTarget target) => CameraUpdate.position(
    center: Geographic(
      lon: target.center.longitude,
      lat: target.center.latitude,
    ),
    zoom: target.zoom,
    bearing: target.bearing,
    pitch: target.pitch,
  );
}
