import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:outdoor_adventure/model/expedition_model.dart';
import 'package:outdoor_adventure/model/marker_model.dart';
import 'package:outdoor_adventure/model/trail_route.dart';
import 'package:outdoor_adventure/repo/route_repo.dart';
import 'package:outdoor_adventure/utils/directions_launcher.dart';
import 'package:outdoor_adventure/view/expedition_map_screen.dart';
import 'package:url_launcher/url_launcher.dart';

/// A trailhead that differs from the expedition's own point.
class _FakeRepo implements RouteRepo {
  @override
  Future<TrailRoute?> getRoute(String trailId) async => TrailRoute.fromPoints(
      trailId, const [LatLng(28.5, 85.5), LatLng(28.6, 85.6)]);

  @override
  Future<List<MarkerModel>> getPois(String trailId) async => const [];
}

void main() {
  test('opens Google Maps externally with the given destination', () async {
    Uri? opened;
    LaunchMode? used;
    final ok = await openDirections(28.1597, 85.338,
        opener: (uri, {mode = LaunchMode.platformDefault}) async {
      opened = uri;
      used = mode;
      return true;
    });

    expect(ok, isTrue);
    expect(used, LaunchMode.externalApplication);
    expect(opened!.host, 'www.google.com');
    expect(opened!.queryParameters['destination'], '28.1597,85.338');
  });

  test('returns false when nothing opens or the launcher throws', () async {
    expect(
        await openDirections(1, 2,
            opener: (uri, {mode = LaunchMode.platformDefault}) async => false),
        isFalse);
    expect(
        await openDirections(1, 2,
            opener: (uri, {mode = LaunchMode.platformDefault}) async =>
                throw Exception('no browser')),
        isFalse);
  });

  testWidgets('Navigate uses the route trailhead and reports failure',
      (tester) async {
    final asked = <LatLng>[];
    await tester.pumpWidget(MaterialApp(
      home: ExpeditionMapScreen(
        expedition: ExpeditionData.langtang,
        repo: _FakeRepo(),
        directions: (lat, lng) async {
          asked.add(LatLng(lat, lng));
          return false;
        },
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Navigate in Google Maps'));
    await tester.pump();

    expect(asked, [const LatLng(28.5, 85.5)]);
    expect(find.text('Could not open Google Maps.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
