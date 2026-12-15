import 'package:flutter/foundation.dart';
import '../model/marker_model.dart';
import '../model/waypoint_model.dart';
import '../repo/marker_repo.dart';
import '../repo/marker_repo_impl.dart';
import '../repo/waypoint_repo.dart';
import '../repo/waypoint_repo_impl.dart';

class MapViewModel extends ChangeNotifier {
  final MarkerRepo _markerRepo;
  final WaypointRepo _waypointRepo;

  List<MarkerModel> _markers = [];
  final Set<String> _visibleTypes = {
    'viewpoint',
    'campsite',
    'water',
    'peak',
    'shelter',
    'point',
  };
  List<WaypointModel> _waypoints = [];
  bool _isLoading = false;

  MapViewModel({
    MarkerRepo? markerRepo,
    WaypointRepo? waypointRepo,
  })  : _markerRepo = markerRepo ?? MarkerRepoImpl(),
        _waypointRepo = waypointRepo ?? WaypointRepoImpl();

  List<MarkerModel> get markers => _markers;
  Set<String> get visibleTypes => _visibleTypes;
  List<WaypointModel> get waypoints => _waypoints;
  bool get isLoading => _isLoading;

  /// Returns markers filtered by visibleTypes
  List<MarkerModel> get visibleMarkers {
    return _markers.where((m) => _visibleTypes.contains(m.type)).toList();
  }

  /// Load markers for a specific trail ID
  Future<void> loadMarkers(String trailId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _markers = await _markerRepo.getMarkersForTrail(trailId);
    } catch (e) {
      debugPrint('Error loading markers: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle visibility of a specific marker type
  void toggleType(String type) {
    if (_visibleTypes.contains(type)) {
      _visibleTypes.remove(type);
    } else {
      _visibleTypes.add(type);
    }
    notifyListeners();
  }

  /// Load user waypoints
  Future<void> loadWaypoints(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _waypoints = await _waypointRepo.getWaypoints(userId);
    } catch (e) {
      debugPrint('Error loading waypoints: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new user waypoint
  Future<void> addWaypoint({
    required String userId,
    required String title,
    String description = '',
    required double latitude,
    required double longitude,
    double altitudeMeters = 0,
  }) async {
    final newWaypoint = WaypointModel(
      id: 'wp_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: title,
      description: description,
      latitude: latitude,
      longitude: longitude,
      altitudeMeters: altitudeMeters,
      timestamp: DateTime.now(),
    );

    _isLoading = true;
    notifyListeners();

    try {
      await _waypointRepo.saveWaypoint(newWaypoint);
      await loadWaypoints(userId);
    } catch (e) {
      debugPrint('Error saving waypoint: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
