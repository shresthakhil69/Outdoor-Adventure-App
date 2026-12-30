import '../model/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_rules.dart';

/// US37: forecast for the dates of a trip.
abstract class WeatherRepo {
  Future<TripForecast> getForecast({
    required String tripId,
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
    double? elevationM,
    bool forceRefresh = false,
  });
}

class WeatherRepoImpl implements WeatherRepo {
  final WeatherSource _source;
  final DateTime Function() _now;
  final Duration cacheFor;

  final Map<String, TripForecast> _cache = {};

  WeatherRepoImpl({
    WeatherSource? source,
    DateTime Function()? now,
    this.cacheFor = const Duration(minutes: 30),
  })  : _source = source ?? WeatherService(),
        _now = now ?? DateTime.now;

  /// Same trip + same dates = same entry. Changing the dates makes a new key,
  /// so the old forecast is never shown for new dates.
  static String cacheKey(String tripId, DateTime start, DateTime end) =>
      '$tripId|${WeatherService.dateOnly(start).toIso8601String()}'
      '|${WeatherService.dateOnly(end).toIso8601String()}';

  @override
  Future<TripForecast> getForecast({
    required String tripId,
    required double lat,
    required double lng,
    required DateTime start,
    required DateTime end,
    double? elevationM,
    bool forceRefresh = false,
  }) async {
    final now = _now();
    final key = cacheKey(tripId, start, end);
    final cached = _cache[key];
    if (!forceRefresh &&
        cached != null &&
        now.difference(cached.fetchedAt) < cacheFor) {
      return cached;
    }

    final window = WeatherService.clampToWindow(start, end, now);
    if (window == null) {
      final past = WeatherService.dateOnly(end).isBefore(WeatherService.dateOnly(now));
      return TripForecast(
        days: const [],
        warnings: const [],
        coversAllDays: false,
        fetchedAt: now,
        note: past
            ? 'This trip is in the past, so there is no forecast.'
            : 'The forecast is available up to '
                '${WeatherService.maxForecastDays} days ahead. Check again closer to your trip.',
      );
    }

    try {
      final days = await _source.fetchDaily(
        lat: lat,
        lng: lng,
        from: window.from,
        to: window.to,
        elevationM: elevationM,
      );
      final wanted = WeatherService.dateOnly(end)
              .difference(WeatherService.dateOnly(start))
              .inDays +
          1;
      final covers = days.length >= wanted;
      final forecast = TripForecast(
        days: days,
        warnings: WeatherRules.warningsFor(days),
        coversAllDays: covers,
        fetchedAt: now,
        note: covers
            ? null
            : 'Only part of your trip is inside the '
                '${WeatherService.maxForecastDays}-day forecast window.',
      );
      _cache[key] = forecast;
      return forecast;
    } on WeatherUnavailable {
      if (cached != null) return cached.asStale(); // better than nothing
      rethrow;
    }
  }
}
