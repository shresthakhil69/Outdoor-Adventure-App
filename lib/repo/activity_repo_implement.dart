import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/activity_record_model.dart';
import 'activity_repo.dart';

class ActivityRepoImplement implements ActivityRepo {
  final FirebaseFirestore? _override;

  ActivityRepoImplement({FirebaseFirestore? firestore}) : _override = firestore;

  CollectionReference<Map<String, dynamic>> _activities(String userId) =>
      (_override ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(userId)
          .collection('activities');

  @override
  Future<void> saveActivity(ActivityRecordModel record) async {
    await _activities(record.userId)
        .doc(record.id.isEmpty ? null : record.id)
        .set(record.toMap());
  }

  @override
  Future<List<ActivityRecordModel>> getActivities(String userId) async {
    final snapshot = await _activities(userId)
        .orderBy('startTime', descending: true)
        .get();

    // Offline with nothing cached also gives an empty result. That is not the
    // same as having no activities, so report it as a failure.
    if (snapshot.docs.isEmpty && snapshot.metadata.isFromCache) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }

    return snapshot.docs
        .map((doc) => ActivityRecordModel.fromMap(doc.data(), doc.id))
        .toList();
  }
}
