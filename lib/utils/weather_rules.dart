import '../model/weather_model.dart';

/// US37: when does the app warn the user? All limits are here so the team
/// can tune them in one place.
class WeatherRules {
  WeatherRules._();

  /// Daily rain total (mm) from which we call it "heavy".
  static const double heavyRainMm = 20;

  /// Daily minimum temperature (Â°C): advisory below this, warning at/below
  /// [freezingC]. Set higher than for adults because of children.
  static const double coldAdvisoryC = 5;
  static const double freezingC = 0;

  /// Daily maximum wind (km/h) for a strong wind warning.
  static const double strongWindKmh = 50;

  /// WMO weather codes.
  static bool isHeavyRainCode(int c) => c == 65 || c == 67 || c == 82;
  static bool isSnowCode(int c) =>
      (c >= 71 && c <= 77) || c == 85 || c == 86;
  static bool isThunderCode(int c) => c >= 95 && c <= 99;

  /// Plain-English text for a WMO weather code.
  static String describe(int code) {
    if (code == 0) return 'Clear sky';
    if (code == 1) return 'Mostly clear';
    if (code == 2) return 'Partly cloudy';
    if (code == 3) return 'Overcast';
    if (code == 45 || code == 48) return 'Fog';
    if (code >= 51 && code <= 55) return 'Drizzle';
    if (code == 56 || code == 57) return 'Freezing drizzle';
    if (code == 61) return 'Light rain';
    if (code == 63) return 'Rain';
    if (code == 65) return 'Heavy rain';
    if (code == 66 || code == 67) return 'Freezing rain';
    if (code == 71) return 'Light snow';
    if (code == 73) return 'Snow';
    if (code == 75) return 'Heavy snow';
    if (code == 77) return 'Snow grains';
    if (code == 80) return 'Light showers';
    if (code == 81) return 'Showers';
    if (code == 82) return 'Violent showers';
    if (code == 85 || code == 86) return 'Snow showers';
    if (code >= 95 && code <= 99) return 'Thunderstorm';
    return 'Unknown';
  }

  static String _t(double v) => '${v.round()}Â°C';

  /// Warnings for the given days, oldest day first.
  static List<WeatherWarning> warningsFor(List<DayForecast> days) {
    final out = <WeatherWarning>[];
    for (final d in days) {
      if (d.precipitationMm >= heavyRainMm || isHeavyRainCode(d.weatherCode)) {
        out.add(WeatherWarning(
          type: WeatherWarningType.heavyRain,
          severity: WarningSeverity.warning,
          date: d.date,
          message: 'Heavy rain expected (${d.precipitationMm.round()} mm). '
              'Trails get slippery and rivers rise. Keep children dry and '
              'consider another day.',
        ));
      }
      if (d.tempMinC <= freezingC) {
        out.add(WeatherWarning(
          type: WeatherWarningType.freezing,
          severity: WarningSeverity.warning,
          date: d.date,
          message: 'Freezing night: down to ${_t(d.tempMinC)}. '
              'Bring warm sleeping bags and layers for everyone.',
        ));
      } else if (d.tempMinC <= coldAdvisoryC) {
        out.add(WeatherWarning(
          type: WeatherWarningType.lowTemperature,
          severity: WarningSeverity.advisory,
          date: d.date,
          message: 'Cold: down to ${_t(d.tempMinC)}. Pack warm clothes, '
              'especially for children.',
        ));
      }
      if (isSnowCode(d.weatherCode)) {
        out.add(WeatherWarning(
          type: WeatherWarningType.snow,
          severity: WarningSeverity.warning,
          date: d.date,
          message: 'Snow expected. Paths may be icy and hard to follow.',
        ));
      }
      if (isThunderCode(d.weatherCode)) {
        out.add(WeatherWarning(
          type: WeatherWarningType.thunderstorm,
          severity: WarningSeverity.warning,
          date: d.date,
          message: 'Thunderstorms possible. Stay off ridges and open ground.',
        ));
      }
      if (d.windMaxKmh >= strongWindKmh) {
        out.add(WeatherWarning(
          type: WeatherWarningType.strongWind,
          severity: WarningSeverity.warning,
          date: d.date,
          message: 'Strong wind up to ${d.windMaxKmh.round()} km/h.',
        ));
      }
    }
    return out;
  }
}
