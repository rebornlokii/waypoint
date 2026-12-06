import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:waypoint/core/config/app_config.dart';
import 'package:waypoint/features/map/domain/map_engine.dart';
import 'package:waypoint/features/map/domain/map_mode.dart';

/// Holds the live [MapEngine] once the active map surface has created it.
///
/// The engine is produced by the presentation layer (it needs a platform
/// controller / WebView), then exposed to the rest of the app here. Null until
/// the map is ready.
class MapEngineNotifier extends Notifier<MapEngine?> {
  @override
  MapEngine? build() => null;

  /// The engine created by the active map surface (null until ready).
  MapEngine? get engine => state;

  /// Attaches the engine created by the active map surface.
  set engine(MapEngine? value) => state = value;
}

final mapEngineProvider = NotifierProvider<MapEngineNotifier, MapEngine?>(
  MapEngineNotifier.new,
);

/// Convenience flag for UI that depends on the map being ready.
final isMapReadyProvider = Provider<bool>((ref) {
  return ref.watch(mapEngineProvider) != null;
});

/// The active 3D rendering mode. Defaults to photorealistic when a Google API
/// key is configured, otherwise the plain MapLibre 3D view (no key required).
class MapModeNotifier extends Notifier<MapMode> {
  @override
  MapMode build() {
    return AppConfig.googleMapsApiKey.isNotEmpty
        ? MapMode.photorealistic
        : MapMode.plain3d;
  }

  void select(MapMode mode) => state = mode;
}

final mapModeProvider = NotifierProvider<MapModeNotifier, MapMode>(
  MapModeNotifier.new,
);

/// Whether the photorealistic engine is currently showing Street View.
class StreetViewOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  bool get open => state;

  set open(bool value) => state = value;
}

final isStreetViewOpenProvider = NotifierProvider<StreetViewOpenNotifier, bool>(
  StreetViewOpenNotifier.new,
);
