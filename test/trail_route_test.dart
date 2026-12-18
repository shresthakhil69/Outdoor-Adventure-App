import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:outdoor_adventure/model/expedition_model.dart';
import 'package:outdoor_adventure/model/marker_model.dart';
import 'package:outdoor_adventure/model/trail_route.dart';
import 'package:outdoor_adventure/repo/route_repo.dart';
import 'package:outdoor_adventure/repo/route_repo_implement.dart';
import 'package:outdoor_adventure/view/expedition_map_screen.dart';

Map<String, TrailRoute> _bundledRoutes() {
  final json = jsonDecode(
          File('assets/data/trail_routes.json').readAsStringSync())
      as Map<String, dynamic>;
  return {
    for (final e in json.entries)
      e.key: TrailRoute.fromMap(e.key, e.value as Map<String, dynamic>)!,
  };
}

List<MarkerModel> _bundledPois() => [
      for (final m in jsonDecode(
              File('assets/data/trail_pois.json').readAsStringSync())
          as List)
        MarkerModel.fromMap(m as Map<String, dynamic>, m['id'] as String),
    ];

class _FakeRepo implements RouteRepo {
  final TrailRoute? route;
  final List<MarkerModel> pois;
  _FakeRepo(this.route, [this.pois = const []]);

  @override
  Future<TrailRoute?> getRoute(String trailId) async => route;

  @override
  Future<List<MarkerModel>> getPois(String trailId) async => pois;
}

void main() {
  test('bbox is [minLng, minLat, maxLng, maxLat] around the route', () {
    final r = TrailRoute.fromPoints(
        't', const [LatLng(28.0, 84.0), LatLng(29.0, 85.0)],
        margin: 0);
    expect(r.bbox, [84.0, 28.0, 85.0, 29.0]);
    expect(r.trailhead, const LatLng(28.0, 84.0));
  });

  test('bundled JSON routes have details and a bbox around every point', () {
    final routes = _bundledRoutes();
    expect(routes.keys, containsAll(['annapurna', 'langtang', 'poon-hill']));
    for (final r in routes.values) {
      expect(r.name, isNotEmpty);
      expect(r.difficulty, isNotEmpty);
      expect(r.distanceKm, greaterThan(0));
      for (final p in r.route) {
        expect(p.longitude, inInclusiveRange(r.bbox[0], r.bbox[2]));
        expect(p.latitude, inInclusiveRange(r.bbox[1], r.bbox[3]));
      }
    }
  });

  test('route round-trips through a Firestore-style map', () {
    final r = _bundledRoutes()['langtang']!;
    final back = TrailRoute.fromMap('langtang', r.toMap())!;
    expect(back.id, 'langtang');
    expect(back.name, r.name);
    expect(back.distanceKm, r.distanceKm);
    expect(back.route.length, r.route.length);
    expect(back.bbox, r.bbox);
  });

  test('a Firestore route without details takes them from the fallback', () {
    final info = _bundledRoutes()['langtang']!;
    final r = TrailRoute.fromMap('langtang', {'route': info.toMap()['route']},
        info: info)!;
    expect(r.name, info.name);
    expect(r.difficulty, info.difficulty);
    expect(r.distanceKm, info.distanceKm);
  });

  test('a document without a route gives null', () {
    expect(TrailRoute.fromMap('x', {'name': 'no route'}), isNull);
  });

  test('every sample POI belongs to a bundled route and has a known type', () {
    final routes = _bundledRoutes();
    final pois = _bundledPois();
    expect(pois.map((m) => m.id).toSet().length, pois.length);
    for (final m in pois) {
      expect(m.title, isNotEmpty);
      expect(routes.containsKey(m.trailId), isTrue);
      expect(['teahouse', 'viewpoint', 'water', 'shelter'], contains(m.type));
    }
  });

  testWidgets('POIs load from JSON when Firestore is unavailable',
      (tester) async {
    // No Firebase app in tests, so the Firestore read fails.
    final pois = await tester
        .runAsync(() => RouteRepoImplement().getPois('langtang'));
    expect(pois!.map((m) => m.type).toSet(),
        {'teahouse', 'viewpoint', 'water', 'shelter'});
  });

  testWidgets('tapping a POI marker shows its name and type', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: ExpeditionMapScreen(
        expedition: ExpeditionData.langtang,
        repo: _FakeRepo(_bundledRoutes()['langtang'],
            _bundledPois().where((m) => m.id == 'lang_lama').toList()),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byIcon(Icons.local_cafe));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Lama Hotel'), findsOneWidget);
    expect(find.text('Teahouse'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('map screen shows trail name, distance and difficulty',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: ExpeditionMapScreen(
        expedition: ExpeditionData.langtang,
        repo: _FakeRepo(_bundledRoutes()['langtang']),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Distance 68 km • Moderate'), findsOneWidget);
    expect(find.text('Langtang Valley & Kyanjin Gompa'), findsWidgets);

    await tester.pumpWidget(const SizedBox()); // close the screen cleanly
  });
}
