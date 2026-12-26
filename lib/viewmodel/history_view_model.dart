import 'package:flutter/foundation.dart';

import '../model/activity_record_model.dart';
import '../repo/activity_repo.dart';
import '../repo/activity_repo_implement.dart';

/// Holds the logged-in user's past hikes and rides.
class HistoryViewModel extends ChangeNotifier {
  final ActivityRepo _repo;

  HistoryViewModel({ActivityRepo? repo})
      : _repo = repo ?? ActivityRepoImplement();

  List<ActivityRecordModel> _activities = [];
  bool _isLoading = false;
  String? _error;
  int _latestLoad = 0;

  List<ActivityRecordModel> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalDistanceKm =>
      _activities.fold(0, (sum, a) => sum + a.distanceKm);

  int get totalDurationSeconds =>
      _activities.fold(0, (sum, a) => sum + a.durationSeconds);

  Future<void> load(String userId) async {
    // Only the latest request may change the list, so a slow answer for a
    // previous account is ignored.
    final request = ++_latestLoad;
    _activities = [];
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repo.getActivities(userId);
      if (request != _latestLoad) return;
      // Sort a copy, newest first.
      _activities = [...result]
        ..sort((a, b) => b.startTime.compareTo(a.startTime));
    } catch (e) {
      if (request != _latestLoad) return;
      debugPrint('Could not load activities: $e');
      _activities = [];
      _error = 'Could not load your activities. Please try again.';
    }

    _isLoading = false;
    notifyListeners();
  }
}
