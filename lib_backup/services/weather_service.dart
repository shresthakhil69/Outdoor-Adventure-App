import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/weather_model.dart';
import '../utils/weather_rules.dart';

/// Where daily forecasts come from. The repo depends on this, so tests can
/// give it a fake.
abstract class WeatherSource {
  Future<List<DayForecast>> fetchDaily({
    required double lat,
    required double lng,
    required DateTime from,
    required DateTime to,
    double? elevationM,
  });
}

/// US37: forecast from Open-Meteo (https://open-meteo.com). Free for
/// non-commercial use, no API key. It forecasts up to 16 days ahead.
class WeatherService implements WeatherSource {
  static const String host = 'api.open-meteo.com';
  static const int maxForecastDays = 16;

  final http.Client _client;
  final Duration timeout;

  WeatherService({http.Client? client, this.timeout = const Duration(seconds: 12)})
      : _client = client ?? http.Client();

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// The part of [start]..[end] the API can answer: today up to today + 15.
  /// Returns null when none of the trip days is inside that window.
  static ({DateTime from, DateTime to})? clampToWindow(
      DateTime start, DateTime end, DateTime now) {
    final today = dateOnly(now);
    final last = today.add(const Duration(days: maxForecastDays - 1));
    var from = dateOnly(start);
    var to = dateOnly(end);
    if (from.isBefore(today)) from = today;
    if (to.isAfter(last)) to = last;
    if (to.isBefore(from)) return null;
    return (from: from, to: to);
  }

  Uri buildUri({
    required double lat,
    required double lng,
    required DateTime from,
    required DateTime to,
    double? elevationM,
  }) {
    return Uri.https(host, '/v1/forecast', {
      'latitude': lat.toStringAsFixed(4),
      'longitude': lng.toStringAsFixed(4),
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
          'precipitation_sum,precipitation_probability_max,wind_speed_10m_max',
      'timezone': 'auto',
      'start_date': _ymd(from),
      'end_date': _ymd(to),
      // Without this the temperature is for the valley, not the trail.
      if (elevationM != null) 'elevation': elevationM.round().toString(),
    });
  }

  /// Turns the API JSON into days. Missing numbers become 0.
  static List<DayForecast> parse(Map<String, dynamic> json) {
    final daily = json['daily'];
    if (daily is! Map) {
      throw const FormatException('No daily data in the forecast response');
    }
    final times = (daily['time'] as List?) ?? const [];
    double num_(String key, int i) {
      final list = daily[key];
      if (list is! List || i >= list.length || list[i] == null) return 0;
      return (list[i] as num).toDouble();
    }

    return [
      for (var i = 0; i < times.length; i++)
        () {
          final code = num_('weather_code', i).round();
          return DayForecast(
            date: DateTime.parse(times[i] as String),
            tempMinC: num_('temperature_2m_min', i),
            tempMaxC: num_('temperature_2m_max', i),
            precipitationMm: num_('precipitation_sum', i),
            precipitationChance: num_('precipitation_probability_max', i).round(),
            windMaxKmh: num_('wind_speed_10m_max', i),
            weatherCode: code,
            summary: WeatherRules.describe(code),
          );
        }(),
    ];
  }

  @override
  Future<List<DayForecast>> fetchDaily({
    required double lat,
    required double lng,
    required DateTime from,
    required DateTime to,
    double? elevationM,
  }) async {
    final uri = buildUri(
        lat: lat, lng: lng, from: from, to: to, elevationM: elevationM);
    final http.Response res;
    try {
      res = await _client.get(uri).timeout(timeout);
    } catch (e) {
      throw WeatherUnavailable('Could not reach the weather service: $e');
    }
    if (res.statusCode != 200) {
      throw WeatherUnavailable('Weather service error (${res.statusCode}).');
    }
    try {
      return parse(jsonDecode(res.body) as Map<String, dynamic>);
    } catch (e) {
      throw WeatherUnavailable('Unexpected weather response: $e');
    }
  }
}
