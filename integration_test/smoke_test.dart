import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:maplibre/maplibre.dart';
import 'package:waypoint/app.dart';

/// On-device smoke test (run on an emulator in CI).
///
/// Boots the real app with no Google API key, so it must fall back to the
/// plain MapLibre 3D surface, and verifies the map + branding render without
/// throwing.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('app boots to a rendered map', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WaypointApp()));

    // Give the platform map view time to come up (no pumpAndSettle: the map
    // animates continuously and would never settle).
    await tester.pump(const Duration(seconds: 4));

    // Branding is present.
    expect(find.text('WAYPOINT'), findsOneWidget);

    // The plain 3D MapLibre surface is mounted (no key => plain mode).
    expect(find.byType(MapLibreMap), findsOneWidget);

    // No Flutter exceptions were raised during boot.
    expect(tester.takeException(), isNull);
  });
}
