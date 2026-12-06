import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:waypoint/features/map/domain/map_engine.dart';

/// Holds the live [MapEngine] once the map widget has created its controller.
///
/// The engine is produced by the presentation layer (it needs the platform
/// `MapController`), then exposed to the rest of the app here. Null until the
/// map is ready.
class MapEngineNotifier extends Notifier<MapEngine?> {
  @override
  MapEngine? build() => null;

  /// The engine created by the map widget (null until ready).
  MapEngine? get engine => state;

  /// Attaches the engine created by the map widget.
  set engine(MapEngine? value) => state = value;
}

final mapEngineProvider = NotifierProvider<MapEngineNotifier, MapEngine?>(
  MapEngineNotifier.new,
);

/// Convenience flag for UI that depends on the map being ready.
final isMapReadyProvider = Provider<bool>((ref) {
  return ref.watch(mapEngineProvider) != null;
});
