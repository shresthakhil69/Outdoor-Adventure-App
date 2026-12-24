import '../model/marker_model.dart';

abstract class MarkerRepo {
  Future<List<MarkerModel>> getMarkersForTrail(String trailId);
  Future<void> addMarker(MarkerModel marker);
}
