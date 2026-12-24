import '../model/marker_model.dart';
import '../model/trail_model.dart';

/// What the app needs from the trail data, whatever the data source is.
abstract class TrailRepo {
  Future<List<TrailModel>> getAllTrails();
  Future<List<TrailModel>> getTrails();
  Future<TrailModel?> getTrailById(String id);
  Future<List<MarkerModel>> getPointsOfInterest(String trailId);
  Future<void> seedTrails(List<TrailModel> trails);
}
