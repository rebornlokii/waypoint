import 'package:material_ui/material_ui.dart';

import 'package:waypoint/core/theme/app_theme.dart';
import 'package:waypoint/features/map/presentation/map_screen.dart';

/// Root application widget: wires routing (Phase 1+), theming, and the home
/// surface (the map).
class WaypointApp extends StatelessWidget {
  const WaypointApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WAYPOINT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MapScreen(),
    );
  }
}
