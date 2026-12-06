import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waypoint/features/map/presentation/map_screen.dart';

/// Stub map surface so the widget test doesn't need a platform map view.
Widget _stubMap(BuildContext context, WidgetRef ref) => const SizedBox.shrink();

void main() {
  testWidgets('WAYPOINT boots to the map screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: MapScreen(mapBuilder: _stubMap)),
      ),
    );

    // Brand chip is present from the first frame (map surface is stubbed).
    expect(find.text('WAYPOINT'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    // Recenter control is hidden until the engine is ready.
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
