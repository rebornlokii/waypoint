import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre/maplibre.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waypoint/core/config/app_config.dart';
import 'package:waypoint/core/theme/app_theme.dart';
import 'package:waypoint/features/location/application/location_providers.dart';
import 'package:waypoint/features/location/data/location_service.dart';
import 'package:waypoint/features/map/application/map_providers.dart';
import 'package:waypoint/features/map/data/google_maps_web_engine.dart';
import 'package:waypoint/features/map/data/maplibre_map_engine.dart';
import 'package:waypoint/features/map/domain/map_engine.dart';
import 'package:waypoint/features/map/domain/map_mode.dart';
import 'package:waypoint/features/map/presentation/google_maps_surface.dart';

/// The central WAYPOINT experience: a full-bleed, immersive 3D map.
///
/// Two switchable 3D modes:
/// - [MapMode.photorealistic]: Google photorealistic 3D + Street View.
/// - [MapMode.plain3d]: clean MapLibre vector 3D (buildings + hillshade).
///
/// [mapBuilder] lets tests (and future engines) supply the map surface without
/// instantiating a real platform map / WebView.
class MapScreen extends ConsumerWidget {
  const MapScreen({super.key, this.mapBuilder});

  /// Builds the map surface. Defaults to the mode-appropriate engine surface.
  final Widget Function(BuildContext context, WidgetRef ref)? mapBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final engine = ref.watch(mapEngineProvider);
    final mode = ref.watch(mapModeProvider);
    final canUsePhotorealistic = AppConfig.googleMapsApiKey.isNotEmpty;

    final surface =
        mapBuilder?.call(context, ref) ??
        switch (mode) {
          MapMode.photorealistic when canUsePhotorealistic =>
            const GoogleMapsSurface(),
          _ => const _MapLibreSurface(),
        };

    return Scaffold(
      body: Stack(
        children: <Widget>[
          // The map fills the screen; everything else floats above it.
          Positioned.fill(child: surface),

          // Brand / title overlay.
          const SafeArea(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Align(alignment: Alignment.topLeft, child: _BrandChip()),
            ),
          ),

          // Mode toggle (only when photorealistic is available).
          if (canUsePhotorealistic)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: _ModeToggle(mode: mode),
                ),
              ),
            ),

          // Map controls (only when the engine is ready).
          if (engine != null)
            Positioned(
              right: AppSpacing.md,
              bottom: AppSpacing.lg,
              child: _MapControls(engine: engine),
            ),
        ],
      ),
    );
  }
}

/// The real MapLibre-backed plain 3D surface (no API key required).
class _MapLibreSurface extends ConsumerWidget {
  const _MapLibreSurface();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Default to the bundled WAYPOINT vector style (custom palette + 3D
    // buildings); allow an external style URL override via --dart-define.
    final options = AppConfig.mapStyleUrl.isNotEmpty
        ? const MapOptions(style: MapStyle.url(AppConfig.mapStyleUrl))
        : const MapOptions(
            style: MapStyle.asset('assets/map/waypoint_style.json'),
            initCamera: CameraUpdate.position(
              center: Geographic(lon: -74.006, lat: 40.7128),
              zoom: 15.5,
              pitch: 55,
              bearing: -20,
            ),
          );

    return MapLibreMap(
      options: options,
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

class _ModeToggle extends ConsumerWidget {
  const _ModeToggle({required this.mode});

  final MapMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.paper.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          final next = switch (mode) {
            MapMode.photorealistic => MapMode.plain3d,
            MapMode.plain3d => MapMode.photorealistic,
          };
          ref.read(mapModeProvider.notifier).select(next);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.layers, color: AppColors.primary, size: 18),
              const SizedBox(width: AppSpacing.xs),
              Text(
                mode.label,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stacked map controls (bottom-right): Street View, my location, recenter.
class _MapControls extends ConsumerWidget {
  const _MapControls({required this.engine});

  final MapEngine engine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streetView = engine is StreetViewSupport
        ? engine as StreetViewSupport
        : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        if (streetView != null) ...<Widget>[
          _StreetViewButton(engine: engine, streetView: streetView),
          const SizedBox(height: AppSpacing.sm),
        ],
        _MyLocationButton(engine: engine),
        const SizedBox(height: AppSpacing.sm),
        _RecenterButton(engine: engine),
      ],
    );
  }
}

class _MyLocationButton extends ConsumerWidget {
  const _MyLocationButton({required this.engine});

  final MapEngine engine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messenger = ScaffoldMessenger.of(context);
    return FloatingActionButton(
      heroTag: 'my_location',
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.ink,
      tooltip: 'Go to my location',
      onPressed: () => unawaited(_goToMyLocation(ref, messenger)),
      child: const Icon(Icons.my_location),
    );
  }

  Future<void> _goToMyLocation(
    WidgetRef ref,
    ScaffoldMessengerState messenger,
  ) async {
    try {
      final position = await ref
          .read(locationServiceProvider)
          .currentPosition();
      await engine.animateCamera(
        CameraTarget(center: position, zoom: 16, pitch: 55),
      );
    } on LocationServiceDisabled {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location service is turned off.')),
      );
    } on LocationPermissionDenied {
      messenger.showSnackBar(
        const SnackBar(content: Text('Location permission was denied.')),
      );
    }
  }
}

class _StreetViewButton extends ConsumerWidget {
  const _StreetViewButton({required this.engine, required this.streetView});

  final MapEngine engine;
  final StreetViewSupport streetView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(isStreetViewOpenProvider);
    return FloatingActionButton(
      heroTag: 'street_view',
      backgroundColor: open ? AppColors.ink : AppColors.primary,
      foregroundColor: Colors.white,
      tooltip: open ? 'Exit Street View' : 'Street View',
      onPressed: () {
        if (open) {
          unawaited(streetView.closeStreetView());
        } else {
          unawaited(streetView.openStreetView(engine.camera.center));
        }
      },
      child: Icon(open ? Icons.close : Icons.streetview),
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
