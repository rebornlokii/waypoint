import 'dart:convert';
import 'dart:math' as math;

import 'package:waypoint/features/map/domain/map_engine.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Street View capability, kept separate from the core [MapEngine] contract so
/// engines that don't support it (e.g. the plain MapLibre view) stay clean.
abstract interface class StreetViewSupport {
  Future<void> openStreetView(LatLng position);
  Future<void> closeStreetView();
}

/// Photorealistic 3D engine backed by the Google Maps JavaScript API
/// (`maps3d` Map3DElement) rendered inside a WebView.
///
/// This is the only single-codebase way to get Google's photorealistic 3D
/// tiles, Street View, and custom info overlays together on Android & iOS.
/// All Google/JS specifics are confined to this file and the bundled
/// `assets/map/waypoint_map.html`.
class GoogleMapsWebEngine implements MapEngine, StreetViewSupport {
  GoogleMapsWebEngine(this._controller);

  final WebViewController _controller;

  CameraTarget? _lastCamera;
  final Map<String, PlaceFeature> _markers = <String, PlaceFeature>{};

  /// Called by the hosting widget for every message from the JS bridge.
  void handleEvent(String event, Map<String, dynamic> payload) {
    switch (event) {
      case 'cameraChanged':
        final lat = (payload['lat'] as num?)?.toDouble();
        final lng = (payload['lng'] as num?)?.toDouble();
        if (lat != null && lng != null) {
          _lastCamera = CameraTarget(
            center: LatLng(lat, lng),
            zoom: _rangeToZoom(
              (payload['range'] as num?)?.toDouble() ?? 2000,
              lat,
            ),
            bearing: (payload['heading'] as num?)?.toDouble() ?? 0,
            pitch: (payload['tilt'] as num?)?.toDouble() ?? 0,
          );
        }
      case 'markerClicked':
        // Reserved for presentation-layer reactions to a marker tap.
        break;
      default:
        break;
    }
  }

  /// Registers a marker so [queryFeatures] can return real, local data.
  void registerMarker(PlaceFeature feature) {
    _markers[feature.id] = feature;
  }

  @override
  CameraTarget get camera =>
      _lastCamera ??
      const CameraTarget(center: LatLng(40.7128, -74.0060), zoom: 15);

  @override
  Future<void> moveCamera(CameraTarget target) async {
    await _send('moveCamera', _cameraArgs(target, animate: false));
    _lastCamera = target;
  }

  @override
  Future<void> animateCamera(CameraTarget target) async {
    await _send('moveCamera', _cameraArgs(target, animate: true));
    _lastCamera = target;
  }

  @override
  Future<List<PlaceFeature>> queryFeatures(Rectangle bounds) async {
    return _markers.values
        .where((feature) {
          final position = feature.position;
          if (position == null) return false;
          return position.latitude >= bounds.southWest.latitude &&
              position.latitude <= bounds.northEast.latitude &&
              position.longitude >= bounds.southWest.longitude &&
              position.longitude <= bounds.northEast.longitude;
        })
        .toList(growable: false);
  }

  @override
  Future<void> openStreetView(LatLng position) {
    return _send('openStreetView', <String, Object>{
      'lat': position.latitude,
      'lng': position.longitude,
    });
  }

  @override
  Future<void> closeStreetView() => _send('closeStreetView', null);

  @override
  Future<void> dispose() async {
    // The WebView lifecycle is owned by the hosting widget.
  }

  Map<String, Object?> _cameraArgs(
    CameraTarget target, {
    required bool animate,
  }) {
    return <String, Object?>{
      'type': 'moveCamera',
      'animate': animate,
      'center': <String, Object>{
        'lat': target.center.latitude,
        'lng': target.center.longitude,
      },
      'range': _zoomToRange(target.zoom, target.center.latitude),
      'heading': target.bearing,
      'tilt': target.pitch,
    };
  }

  Future<void> _send(String type, Map<String, Object?>? args) {
    final command = <String, Object?>{'type': type, ...?args};
    return _controller.runJavaScript(
      'window.waypointCommand(${jsonEncode(jsonEncode(command))});',
    );
  }

  /// Rough zoom ↔ camera-range mapping (meters). Good enough for a usable 3D
  /// camera; replace with a projection-accurate formula if precise framing
  /// matters.
  double _zoomToRange(double zoom, double latitude) {
    final metersPerPixel =
        156543.03392 * math.cos(latitude * math.pi / 180) / math.pow(2, zoom);
    return (metersPerPixel * 800).clamp(50, 50000).toDouble();
  }

  double _rangeToZoom(double range, double latitude) {
    final metersPerPixel = range / 800;
    final ratio =
        156543.03392 * math.cos(latitude * math.pi / 180) / metersPerPixel;
    return math.log(ratio) / math.ln2;
  }
}
