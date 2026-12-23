import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/marker_model.dart';
import '../model/trail_model.dart';
import 'trail_repo.dart';

class TrailRepoImplement implements TrailRepo {
  final FirebaseFirestore _firestore;

  TrailRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<TrailModel>> getAllTrails() async {
    try {
      final snapshot = await _firestore.collection('trails').get();
      return snapshot.docs
          .map((doc) => TrailModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<List<TrailModel>> getTrails() async {
    return await getAllTrails();
  }

  @override
  Future<TrailModel?> getTrailById(String id) async {
    try {
      final doc = await _firestore.collection('trails').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return TrailModel.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<List<MarkerModel>> getPointsOfInterest(String trailId) async {
    try {
      final snapshot = await _firestore
          .collection('markers')
          .where('trailId', isEqualTo: trailId)
          .get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => MarkerModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Future<void> seedTrails(List<TrailModel> trails) async {
    for (final t in trails) {
      await _firestore.collection('trails').doc(t.id).set(t.toMap());
    }
  }
}
