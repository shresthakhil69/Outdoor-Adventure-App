import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/activity_record_model.dart';
import 'activity_repo.dart';

class ActivityRepoImplement implements ActivityRepo {
  final FirebaseFirestore _firestore;

  ActivityRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final List<ActivityRecordModel> _localActivities = [];

  @override
  Future<void> saveActivity(ActivityRecordModel record) async {
    try {
      await _firestore
          .collection('users')
          .doc(record.userId)
          .collection('activities')
          .doc(record.id)
          .set(record.toMap());
    } catch (_) {}

    _localActivities.removeWhere((a) => a.id == record.id);
    _localActivities.add(record);
  }

  @override
  Future<List<ActivityRecordModel>> getActivities(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('activities')
          .orderBy('startTime', descending: true)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => ActivityRecordModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    final list = _localActivities.where((a) => a.userId == userId).toList();
    list.sort((a, b) => b.startTime.compareTo(a.startTime));
    return list;
  }
}
