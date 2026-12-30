import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/waypoint_model.dart';
import 'waypoint_repo.dart';

class WaypointRepoImplement implements WaypointRepo {
  final FirebaseFirestore _firestore;

  WaypointRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final List<WaypointModel> _localWaypoints = [];

  @override
  Future<void> saveWaypoint(WaypointModel waypoint) async {
    try {
      await _firestore
          .collection('users')
          .doc(waypoint.userId)
          .collection('waypoints')
          .doc(waypoint.id)
          .set(waypoint.toMap());
    } catch (_) {}

    _localWaypoints.add(waypoint);
  }

  @override
  Future<List<WaypointModel>> getWaypoints(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('waypoints')
          .orderBy('timestamp', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => WaypointModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    return _localWaypoints.where((w) => w.userId == userId).toList();
  }
}
