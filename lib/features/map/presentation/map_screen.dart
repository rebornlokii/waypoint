import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waypoint/core/config/app_config.dart';
import 'package:waypoint/core/theme/app_theme.dart';
import 'package:waypoint/features/map/application/map_providers.dart';
import 'package:waypoint/features/map/data/maplibre_map_engine.dart';
import 'package:waypoint/features/map/domain/map_engine.dart';

/// The central WAYPOINT experience: a full-bleed, immersive map.
///
/// Phase 0 goal ("hello map"): render a styled MapLibre basemap with a minimal,
/// distinctive overlay. Camera controls are wired through the [MapEngine] seam.
///
/// [mapBuilder] lets tests (and future engines) supply the map surface without
/// instantiating a real platform map.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key, this.mapBuilder});

  /// Builds the map surface. Defaults to a real MapLibre map.
  final Widget Function(BuildContext context, WidgetRef ref)? mapBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(mapEngineProvider);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // The map fills the screen; everything else floats above it.
          Positioned.fill(
            child: mapBuilder?.call(context, ref) ?? _MapLibreSurface(),
          ),

          // Brand / title overlay.
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Align(alignment: Alignment.topLeft, child: _BrandChip()),
            ),
          ),

          // Recenter / animate control (only when the engine is ready).
          if (engine != null)
            Positioned(
              right: AppSpacing.md,
              bottom: AppSpacing.lg,
              child: _RecenterButton(engine: engine),
            ),
        ],
      ),
    );
  }
}

/// The real MapLibre-backed map surface (excluded from widget tests via
/// [MapScreen.mapBuilder]).
class _MapLibreSurface extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MapLibreMap(
      options: AppConfig.mapStyleUrl.isEmpty
          ? const MapOptions()
          : const MapOptions(style: MapStyle.url(AppConfig.mapStyleUrl)),
      onMapCreated: (controller) {
        ref.read(mapEngineProvider.notifier).engine = MapLibreMapEngine(
          controller,
        );
      },
    );
  }
}

class _BrandChip extends StatelessWidget {
  const _BrandChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.explore, color: AppColors.primary),
          SizedBox(width: AppSpacing.sm),
          Text(
            AppConfig.appName,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecenterButton extends StatelessWidget {
  const _RecenterButton({required this.engine});

  final MapEngine engine;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'recenter',
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      tooltip: 'Animate to a world view',
      onPressed: () => unawaited(
        engine.animateCamera(
          const CameraTarget(center: LatLng(20, 0), zoom: 2.2),
        ),
      ),
      child: const Icon(Icons.public),
    );
  }
}
