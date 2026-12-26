import '../model/activity_record_model.dart';

abstract class ActivityRepo {
  Future<void> saveActivity(ActivityRecordModel record);

  /// Newest first. Throws if the records cannot be read.
  Future<List<ActivityRecordModel>> getActivities(String userId);
}
