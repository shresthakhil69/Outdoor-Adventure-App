import '../model/waypoint_model.dart';

abstract class WaypointRepo {
  Future<void> saveWaypoint(WaypointModel waypoint);
  Future<List<WaypointModel>> getWaypoints(String userId);
}
