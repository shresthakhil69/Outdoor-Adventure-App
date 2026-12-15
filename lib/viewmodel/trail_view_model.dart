import 'package:flutter/foundation.dart';

import '../constants/sample_trails.dart';
import '../model/trail_model.dart';
import '../repo/trail_repo.dart';
import '../repo/trail_repo_implement.dart';

/// Holds the trail list and all the search / filter logic for the Home screen.
/// The view only reads these values and calls the methods below.
class TrailViewModel extends ChangeNotifier {
  final TrailRepo _repo;

  TrailViewModel({TrailRepo? repo}) : _repo = repo ?? TrailRepoImplement();

  // ---- data state ---------------------------------------------------------
  List<TrailModel> _allTrails = [];
  bool _loading = false;
  String? _error;

  List<TrailModel> get allTrails => _allTrails;
  bool get loading => _loading;
  bool get isLoading => _loading;
  String? get error => _error;

  // ---- filter state -------------------------------------------------------
  static const double maxDistanceLimit = 200;
  static const double maxGainLimit = 4000;
  static const double maxHoursLimit = 200;

  String _query = '';
  int _category = 0; // 0 All, 1 Trekking 3000m+, 2 MTB, 3 Pilgrimage, 4 Teahouse
  String? _difficulty; // null = any
  double _maxDistanceKm = maxDistanceLimit;
  double _maxGainM = maxGainLimit;
  double _maxHours = maxHoursLimit;
  String _sortMode = 'rating'; // 'rating' | 'popularity'

  String get query => _query;
  int get category => _category;
  String? get difficulty => _difficulty;
  double get maxDistanceKm => _maxDistanceKm;
  double get maxGainM => _maxGainM;
  double get maxHours => _maxHours;
  String get sortMode => _sortMode;

  bool get hasActiveFilters =>
      _difficulty != null ||
          _maxDistanceKm < maxDistanceLimit ||
          _maxGainM < maxGainLimit ||
          _maxHours < maxHoursLimit;

  // ---- loading ------------------------------------------------------------
  Future<void> loadTrails() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final trails = await _repo.getAllTrails();
      // Until the collection is seeded, show the sample trails so the
      // screen is never empty. Remove this fallback after seeding.
      _allTrails = trails.isEmpty ? sampleTrails : trails;
    } catch (e) {
      _error = 'Could not load trails. Please try again.';
      debugPrint('loadTrails error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Run once to fill Firestore with the sample trails.
  Future<void> seedSampleTrails() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _repo.seedTrails(sampleTrails);
      _allTrails = await _repo.getAllTrails();
    } catch (e) {
      _error = 'Could not save sample trails.';
      debugPrint('seedSampleTrails error: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // ---- changing the filters ----------------------------------------------
  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setCategory(int index) {
    _category = index;
    notifyListeners();
  }

  void applyFilters({
    required String? difficulty,
    required double maxDistanceKm,
    required double maxGainM,
    required double maxHours,
  }) {
    _difficulty = difficulty;
    _maxDistanceKm = maxDistanceKm;
    _maxGainM = maxGainM;
    _maxHours = maxHours;
    notifyListeners();
  }

  /// US19: Set sort mode ('rating' | 'popularity')
  void setSort(String mode) {
    _sortMode = mode;
    notifyListeners();
  }

  void resetFilters() {
    _difficulty = null;
    _maxDistanceKm = maxDistanceLimit;
    _maxGainM = maxGainLimit;
    _maxHours = maxHoursLimit;
    _sortMode = 'rating';
    notifyListeners();
  }

  // ---- the result the screen shows ---------------------------------------
  bool _matchesCategory(TrailModel t) {
    switch (_category) {
      case 1:
        return t.maxElevationM >= 3000;
      case 2:
        return t.activity == 'Cycling';
      case 3:
        return t.tags.contains('Pilgrimage');
      case 4:
        return t.tags.contains('Teahouse');
      default:
        return true;
    }
  }

  List<TrailModel> get visibleTrails {
    final q = _query.trim().toLowerCase();
    final filtered = _allTrails.where((t) {
      final matchesText = q.isEmpty ||
          t.name.toLowerCase().contains(q) ||
          t.region.toLowerCase().contains(q) ||
          t.subtitle.toLowerCase().contains(q);
      final matchesDifficulty = _difficulty == null || t.difficulty == _difficulty;
      return matchesText &&
          _matchesCategory(t) &&
          matchesDifficulty &&
          t.distanceKm <= _maxDistanceKm &&
          t.elevationGainM <= _maxGainM &&
          t.durationHours <= _maxHours;
    }).toList();

    if (_sortMode == 'popularity' || _sortMode == 'review_count') {
      filtered.sort((a, b) => b.reviewCount.compareTo(a.reviewCount));
    } else {
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return filtered;
  }
}
