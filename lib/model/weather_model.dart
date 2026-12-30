/// One day of forecast for a trip (US37).
class DayForecast {
  final DateTime date;
  final double tempMinC;
  final double tempMaxC;
  final double precipitationMm;
  final int precipitationChance; // percent, 0 when the source has none
  final double windMaxKmh;
  final int weatherCode; // WMO code
  final String summary; // plain English, e.g. "Light rain"

  const DayForecast({
    required this.date,
    required this.tempMinC,
    required this.tempMaxC,
    required this.precipitationMm,
    required this.precipitationChance,
    required this.windMaxKmh,
    required this.weatherCode,
    required this.summary,
  });
}

enum WeatherWarningType { heavyRain, lowTemperature, freezing, snow, thunderstorm, strongWind }

enum WarningSeverity { advisory, warning }

class WeatherWarning {
  final WeatherWarningType type;
  final WarningSeverity severity;
  final DateTime date;
  final String message;

  const WeatherWarning({
    required this.type,
    required this.severity,
    required this.date,
    required this.message,
  });
}

/// The forecast the trip screen shows: one entry per trip day we could get,
/// plus warnings. [coversAllDays] is false when some trip days are outside
/// the ~16 day forecast window (or already in the past).
class TripForecast {
  final List<DayForecast> days;
  final List<WeatherWarning> warnings;
  final bool coversAllDays;
  final String? note; // e.g. "Forecast is available up to 16 days ahead."
  final DateTime fetchedAt;
  final bool isStale; // true when shown from cache because the network failed

  const TripForecast({
    required this.days,
    required this.warnings,
    required this.coversAllDays,
    required this.fetchedAt,
    this.note,
    this.isStale = false,
  });

  bool get hasWarnings => warnings.isNotEmpty;

  TripForecast asStale() => TripForecast(
        days: days,
        warnings: warnings,
        coversAllDays: coversAllDays,
        fetchedAt: fetchedAt,
        note: note,
        isStale: true,
      );
}

/// Thrown when no forecast can be shown at all.
class WeatherUnavailable implements Exception {
  final String message;
  const WeatherUnavailable(this.message);
  @override
  String toString() => message;
}
