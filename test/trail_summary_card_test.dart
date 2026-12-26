import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/widgets/trail_summary_card.dart';

TrailModel _trail(String difficulty, double hours) => TrailModel(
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
  testWidgets('shows duration and difficulty badge', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: TrailSummaryCard(trail: _trail('Hard', 4.5))),
    ));
    expect(find.text('4h 30m'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
  });

  test('each difficulty has its own badge colour', () {
    final colours = {
      for (final d in ['Easy', 'Moderate', 'Hard'])
        TrailSummaryCard.difficultyColors(d).$1,
    };
    expect(colours, hasLength(3));
  });
}
