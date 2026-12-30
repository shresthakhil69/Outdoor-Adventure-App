import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

/// Map data for one trail: trailhead, the drawn route and its bounding box.
/// Stored on the Firestore `trails/{trailId}` document (fields `trailhead`,
/// `route`, `bbox`), so TrailModel itself does not need to change.
class TrailRoute {
  final String trailId;
  final LatLng trailhead;
  final List<LatLng> route;

  /// [minLng, minLat, maxLng, maxLat]
  final List<double> bbox;

  final String name;
  final String difficulty; // Easy, Moderate, Hard
  final double? distanceKm; // null when unknown

  String get id => trailId;

  const TrailRoute({
    required this.trailId,
    required this.trailhead,
    required this.route,
    required this.bbox,
    this.name = '',
    this.difficulty = '',
    this.distanceKm,
  });

  /// Builds the bbox from the route points (plus a small margin).
  factory TrailRoute.fromPoints(
    String trailId,
    List<LatLng> route, {
    LatLng? trailhead,
    double margin = 0.02,
    String name = '',
    String difficulty = '',
    double? distanceKm,
  }) {
    var minLat = route.first.latitude, maxLat = route.first.latitude;
    var minLng = route.first.longitude, maxLng = route.first.longitude;
    for (final p in route) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    return TrailRoute(
      trailId: trailId,
      trailhead: trailhead ?? route.first,
      route: route,
      bbox: [minLng - margin, minLat - margin, maxLng + margin, maxLat + margin],
      name: name,
      difficulty: difficulty,
      distanceKm: distanceKm,
    );
  }

  /// Returns null when the document has no usable route.
  /// [info] supplies name, difficulty and distance if [m] does not have them.
  static TrailRoute? fromMap(String trailId, Map<String, dynamic> m,
      {TrailRoute? info}) {
    final name = (m['name'] as String?) ?? info?.name ?? '';
    final difficulty = (m['difficulty'] as String?) ?? info?.difficulty ?? '';
    final distanceKm =
        (m['distanceKm'] as num?)?.toDouble() ?? info?.distanceKm;

    final raw = m['route'];
    if (raw is! List || raw.length < 2) return null;
    final points = <LatLng>[
      for (final p in raw)
        if (p is Map) LatLng((p['lat'] as num).toDouble(), (p['lng'] as num).toDouble()),
    ];
    if (points.length < 2) return null;

    LatLng? head;
    final th = m['trailhead'];
    if (th is Map) {
      head = LatLng((th['lat'] as num).toDouble(), (th['lng'] as num).toDouble());
    } else if (th is GeoPoint) {
      head = LatLng(th.latitude, th.longitude);
    }

    final b = m['bbox'];
    if (b is List && b.length == 4) {
      return TrailRoute(
        trailId: trailId,
        trailhead: head ?? points.first,
        route: points,
        bbox: [for (final v in b) (v as num).toDouble()],
        name: name,
        difficulty: difficulty,
        distanceKm: distanceKm,
      );
    }
    return TrailRoute.fromPoints(trailId, points,
        trailhead: head,
        name: name,
        difficulty: difficulty,
        distanceKm: distanceKm);
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'difficulty': difficulty,
        'distanceKm': distanceKm,
        'trailhead': {'lat': trailhead.latitude, 'lng': trailhead.longitude},
        'route': [
          for (final p in route) {'lat': p.latitude, 'lng': p.longitude},
        ],
        'bbox': bbox,
      };
}
