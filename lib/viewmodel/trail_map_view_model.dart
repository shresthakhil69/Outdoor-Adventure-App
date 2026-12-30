import 'package:flutter/foundation.dart';

import '../model/marker_model.dart';
import '../model/trail_route.dart';
import '../repo/route_repo.dart';
import '../repo/route_repo_implement.dart';

/// Route + points of interest for the map of one trail.
class TrailMapViewModel extends ChangeNotifier {
  final RouteRepo _repo;
  TrailMapViewModel({RouteRepo? repo}) : _repo = repo ?? RouteRepoImplement();

  TrailRoute? _route;
  List<MarkerModel> _pois = [];
  bool _loading = false;

  TrailRoute? get route => _route;
  List<MarkerModel> get pois => _pois;
  bool get isLoading => _loading;

  bool _disposed = false;

  Future<void> load(String trailId) async {
    _loading = true;
    notifyListeners();
    final route = await _repo.getRoute(trailId);
    if (_disposed) return; // the screen was closed while loading
    final pois = await _repo.getPois(trailId);
    if (_disposed) return;
    _route = route;
    _pois = pois;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
