import '../model/marker_model.dart';
import '../model/trail_route.dart';

abstract class RouteRepo {
  /// Route for a trail, or null if there is none anywhere.
  Future<TrailRoute?> getRoute(String trailId);

  /// Points of interest (teahouse, viewpoint, water, shelter...) of a trail.
  Future<List<MarkerModel>> getPois(String trailId);
}
