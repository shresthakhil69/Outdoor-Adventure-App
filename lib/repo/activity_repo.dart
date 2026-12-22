import '../model/activity_record_model.dart';

abstract class ActivityRepo {
  /// Save a new activity record to Firestore at users/{userId}/activities/{id}
  Future<void> saveActivity(ActivityRecordModel record);

  /// Fetch all activity records for a user sorted newest first
  Future<List<ActivityRecordModel>> getActivities(String userId);
}
