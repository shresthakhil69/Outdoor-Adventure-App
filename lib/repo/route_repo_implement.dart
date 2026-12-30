import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../model/marker_model.dart';
import '../model/trail_route.dart';
import 'route_repo.dart';

/// Reads route + POIs from Firestore. Both fall back to the bundled JSON
/// files when Firestore has none (or the user is offline).
class RouteRepoImplement implements RouteRepo {
  static const routesAsset = 'assets/data/trail_routes.json';
  static const poisAsset = 'assets/data/trail_pois.json';

  final FirebaseFirestore? _injected;
  final AssetBundle? _bundle;
  RouteRepoImplement({FirebaseFirestore? firestore, AssetBundle? bundle})
      : _injected = firestore,
        _bundle = bundle;

  FirebaseFirestore get _firestore => _injected ?? FirebaseFirestore.instance;

  @override
  Future<TrailRoute?> getRoute(String trailId) async {
    final bundled = await _bundledRoute(trailId);
    try {
      final doc = await _firestore.collection('trails').doc(trailId).get();
      final data = doc.data();
      if (data != null) {
        final route = TrailRoute.fromMap(trailId, data, info: bundled);
        if (route != null) return route;
      }
    } catch (e) {
      debugPrint('Route from Firestore failed for $trailId: $e');
    }
    return bundled;
  }

  Future<TrailRoute?> _bundledRoute(String trailId) async {
    try {
      final text = await (_bundle ?? rootBundle).loadString(routesAsset);
      final data = (jsonDecode(text) as Map<String, dynamic>)[trailId];
      if (data is! Map<String, dynamic>) return null;
      return TrailRoute.fromMap(trailId, data);
    } catch (e) {
      debugPrint('Bundled route data could not be read: $e');
      return null;
    }
  }

  @override
  Future<List<MarkerModel>> getPois(String trailId) async {
    try {
      final snap = await _firestore
          .collection('markers')
          .where('trailId', isEqualTo: trailId)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map(MarkerModel.fromFirestore).toList();
      }
    } catch (e) {
      debugPrint('POIs from Firestore failed for $trailId: $e');
    }
    return _bundledPois(trailId);
  }

  Future<List<MarkerModel>> _bundledPois(String trailId) async {
    try {
      final text = await (_bundle ?? rootBundle).loadString(poisAsset);
      return [
        for (final m in jsonDecode(text) as List)
          if (m['trailId'] == trailId)
            MarkerModel.fromMap(m as Map<String, dynamic>, m['id'] as String),
      ];
    } catch (e) {
      debugPrint('Bundled POI data could not be read: $e');
      return [];
    }
  }
}
