import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:outdoor_adventure/widgets/trail_tile_layer.dart';

void main() {
  testWidgets('a missing tile shows a short note that goes away',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: FlutterMap(
        options: MapOptions(initialCenter: LatLng(28.2, 85.4)),
        children: [TrailTiles()],
      ),
    ));
    expect(find.text(TrailTiles.missingMessage), findsNothing);

    // Report a failed tile the way flutter_map does.
    final layer = tester.widget<TileLayer>(find.byType(TileLayer));
    layer.errorTileCallback!(
        _FakeTile(), Exception('offline'), StackTrace.empty);
    await tester.pump();
    expect(find.text(TrailTiles.missingMessage), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    expect(find.text(TrailTiles.missingMessage), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });
}

class _FakeTile extends Fake implements TileImage {}
