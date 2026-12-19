import 'package:flutter/foundation.dart';

// ---------------------------------------------------------------------------
// TODO: remove when Aayush merges.
// Temporary copy of the shared data contract. Delete this block and import
// model/activity_record_model.dart, repo/activity_repo.dart and
// repo/activity_repo_implement.dart instead.
// ---------------------------------------------------------------------------
class ActivityRecordModel {
  final String id;
  final String userId;
  final String type; // 'hike' or 'ride'
  final String? trailId;
  final DateTime startTime;
  final DateTime endTime;
  final double distanceKm;
  final int durationSeconds;
  final double elevationGainM;
  final double avgSpeedKmh;
  final double maxSpeedKmh;

  const ActivityRecordModel({
    required this.id,
    required this.userId,
    required this.type,
    this.trailId,
    required this.startTime,
    required this.endTime,
    required this.distanceKm,
    required this.durationSeconds,
    required this.elevationGainM,
    required this.avgSpeedKmh,
    required this.maxSpeedKmh,
  });
}

abstract class ActivityRepo {
  Future<void> saveActivity(ActivityRecordModel record);

  /// Newest first.
  Future<List<ActivityRecordModel>> getActivities(String userId);
}

// TODO: remove sample data
class _SampleActivityRepo implements ActivityRepo {
  @override
  Future<void> saveActivity(ActivityRecordModel record) async {}

  @override
  Future<List<ActivityRecordModel>> getActivities(String userId) async {
    ActivityRecordModel sample(
      String id,
      String type,
      DateTime start, {
      required double km,
      required int minutes,
      required double climb,
      required double maxSpeed,
    }) {
      return ActivityRecordModel(
        id: id,
        userId: userId,
        type: type,
        startTime: start,
        endTime: start.add(Duration(minutes: minutes)),
        distanceKm: km,
        durationSeconds: minutes * 60,
        elevationGainM: climb,
        avgSpeedKmh: km / (minutes / 60),
        maxSpeedKmh: maxSpeed,
      );
    }

    // Deliberately out of order, so the view model's sorting is exercised.
    return [
      sample('s1', 'hike', DateTime(2026, 11, 2, 7, 30),
          km: 8.4, minutes: 195, climb: 620, maxSpeed: 5.8),
      sample('s2', 'ride', DateTime(2026, 12, 14, 6, 45),
          km: 32.1, minutes: 110, climb: 410, maxSpeed: 46.5),
      sample('s3', 'hike', DateTime(2026, 12, 6, 8, 0),
          km: 12.7, minutes: 285, climb: 940, maxSpeed: 6.2),
      sample('s4', 'ride', DateTime(2026, 10, 19, 16, 10),
          km: 18.6, minutes: 68, climb: 230, maxSpeed: 39.0),
    ];
  }
}

/// Holds the logged-in user's past hikes and rides.
class HistoryViewModel extends ChangeNotifier {
  final ActivityRepo _repo;

  // TODO: default to ActivityRepoImplement() when Aayush merges.
  HistoryViewModel({ActivityRepo? repo}) : _repo = repo ?? _SampleActivityRepo();

  List<ActivityRecordModel> _activities = [];
  bool _isLoading = false;
  String? _error;

  List<ActivityRecordModel> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalDistanceKm =>
      _activities.fold(0, (sum, a) => sum + a.distanceKm);

  int get totalDurationSeconds =>
      _activities.fold(0, (sum, a) => sum + a.durationSeconds);

  Future<void> load(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repo.getActivities(userId);
      // Sort a copy, newest first.
      _activities = [...result]
        ..sort((a, b) => b.startTime.compareTo(a.startTime));
    } catch (e) {
      debugPrint('Could not load activities: $e');
      _activities = [];
      _error = 'Could not load your activities. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }
}
