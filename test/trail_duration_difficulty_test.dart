import 'package:flutter_test/flutter_test.dart';

import 'package:outdoor_adventure/model/trail_model.dart';

TrailModel _trail({double hours = 4.5, String difficulty = 'Hard'}) =>
    TrailModel(
      id: 't1',
      name: 'Test Trek',
      subtitle: '',
      region: '',
      activity: 'Trekking',
      difficulty: difficulty,
      distanceKm: 10,
      durationHours: hours,
      elevationGainM: 500,
      maxElevationM: 2000,
      lat: 0,
      lng: 0,
    );

void main() {
  test('duration reads as hours, minutes or days', () {
    expect(_trail(hours: 4.5).durationLabel, '4h 30m');
    expect(_trail(hours: 5).durationLabel, '5h');
    expect(_trail(hours: 4.999).durationLabel, '5h');
    expect(_trail(hours: 24).durationLabel, '1 day');
    expect(_trail(hours: 168).durationLabel, '7 days');
  });

  test('each difficulty level has its own explanation', () {
    final texts = {
      for (final d in ['Easy', 'Moderate', 'Hard'])
        _trail(difficulty: d).difficultyDescription,
    };
    expect(texts, hasLength(3));
    expect(texts, isNot(contains('')));
    expect(_trail(difficulty: 'Unknown').difficultyDescription, '');
  });
}