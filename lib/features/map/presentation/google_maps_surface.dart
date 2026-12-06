import 'dart:async' show unawaited;
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waypoint/core/config/app_config.dart';
import 'package:waypoint/features/map/application/map_providers.dart';
import 'package:waypoint/features/map/data/google_maps_web_engine.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Hosts the Google Maps JS API (photorealistic 3D + Street View) inside a
/// WebView and exposes a [GoogleMapsWebEngine] through [mapEngineProvider].
///
/// The bundled `assets/map/waypoint_map.html` does the actual rendering; this
/// widget owns the WebView lifecycle and the Flutter↔JS message bridge.
class GoogleMapsSurface extends ConsumerStatefulWidget {
  const GoogleMapsSurface({super.key});

  @override
  ConsumerState<GoogleMapsSurface> createState() => _GoogleMapsSurfaceState();
}

class _GoogleMapsSurfaceState extends ConsumerState<GoogleMapsSurface> {
  late final WebViewController _controller;
  GoogleMapsWebEngine? _engine;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_controller.setJavaScriptMode(JavaScriptMode.unrestricted));
    unawaited(_controller.setBackgroundColor(const Color(0xFF0E7C7B)));
    unawaited(
      _controller.addJavaScriptChannel(
        'Waypoint',
        onMessageReceived: _onMessage,
      ),
    );
    unawaited(_controller.loadFlutterAsset('assets/map/waypoint_map.html'));
  }

  void _onMessage(JavaScriptMessage message) {
    dynamic decoded;
    try {
      decoded = jsonDecode(message.message);
    } on FormatException {
      return;
    }
    final map = decoded as Map<String, dynamic>;
    final event = map['event'] as String? ?? '';
    final payload = (map['payload'] as Map<String, dynamic>?) ?? const {};

    switch (event) {
      case 'bridgeReady':
        unawaited(_initMap());
      case 'ready':
        final engine = GoogleMapsWebEngine(_controller);
        _engine = engine;
        ref.read(mapEngineProvider.notifier).engine = engine;
      case 'cameraChanged':
      case 'markerClicked':
        _engine?.handleEvent(event, payload.cast<String, dynamic>());
      case 'streetViewOpened':
        ref.read(isStreetViewOpenProvider.notifier).open = true;
      case 'streetViewClosed':
        ref.read(isStreetViewOpenProvider.notifier).open = false;
      default:
        break;
    }
  }

  Future<void> _initMap() {
    final init = jsonEncode(<String, Object?>{
      'type': 'init',
      'apiKey': AppConfig.googleMapsApiKey,
      'mode': 'HYBRID',
      'center': <String, Object>{'lat': 40.7128, 'lng': -74.0060},
    });
    return _controller.runJavaScript(
      'window.waypointCommand(${jsonEncode(init)});',
    );
  }

  @override
  void dispose() {
    if (_engine != null) {
      ref.read(mapEngineProvider.notifier).engine = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0E7C7B),
      child: WebViewWidget(controller: _controller),
    );
  }
}
