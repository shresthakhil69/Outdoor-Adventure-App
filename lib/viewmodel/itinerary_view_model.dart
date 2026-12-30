import 'package:flutter/foundation.dart';

import '../model/itinerary_day.dart';

/// Keeps the day-by-day itinerary the user wrote for each trail.
/// Frontend only for now: plans live in memory until a backend is added.
class ItineraryViewModel extends ChangeNotifier {
  final Map<String, List<ItineraryDay>> _plans = {};

  /// Days saved for [trailId] (empty list if none yet).
  List<ItineraryDay> daysFor(String trailId) =>
      List.unmodifiable(_plans[trailId] ?? const <ItineraryDay>[]);

  bool hasItinerary(String trailId) => (_plans[trailId] ?? const []).isNotEmpty;

  /// Replaces the plan for [trailId]. Fully empty days are dropped.
  void save(String trailId, List<ItineraryDay> days) {
    final cleaned = days.where((d) => !d.isEmpty).toList();
    if (cleaned.isEmpty) {
      _plans.remove(trailId);
    } else {
      _plans[trailId] = cleaned;
    }
    notifyListeners();
  }
}
