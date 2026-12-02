import '../model/trail_model.dart';

/// What the app needs from the trail data, whatever the data source is.
abstract class TrailRepo {
  Future<List<TrailModel>> getAllTrails();
  Future<void> seedTrails(List<TrailModel> trails);
}
