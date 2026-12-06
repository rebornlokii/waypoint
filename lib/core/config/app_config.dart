/// Application-wide configuration.
///
/// Values here are compile-time constants sourced from `--dart-define` so that
/// no secrets or environment-specific endpoints are committed to the repo.
/// See `.env.example` for the full list.
library;

abstract final class AppConfig {
  /// Human-readable app name.
  static const String appName = 'WAYPOINT';

  /// Map style URL. Leave empty to use the MapLibre demo style (no config).
  /// Override at build/run time:
  ///   --dart-define=MAP_STYLE_URL=https://example.com/style.json
  static const String mapStyleUrl = String.fromEnvironment('MAP_STYLE_URL');

  /// Optional Mapbox access token (only needed for the Mapbox fallback engine).
  static const String mapboxAccessToken = String.fromEnvironment(
    'MAPBOX_ACCESS_TOKEN',
  );

  /// Optional geocoder/search API key (open geocoders need none).
  static const String geocoderApiKey = String.fromEnvironment(
    'GEOCODER_API_KEY',
  );
}
