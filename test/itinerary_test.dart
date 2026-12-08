import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:outdoor_adventure/model/itinerary_day.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/view/trail_detail_screen.dart';
import 'package:outdoor_adventure/viewmodel/itinerary_view_model.dart';
import 'package:provider/provider.dart';

const _trail = TrailModel(
  id: 't1',
  name: 'Poon Hill',
  subtitle: 'Annapurna',
  region: 'Kaski',
  activity: 'Trekking',
  difficulty: 'Easy',
  distanceKm: 30,
  durationHours: 20,
  elevationGainM: 1500,
  maxElevationM: 3210,
  lat: 28.4,
  lng: 83.7,
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('save keeps non-empty days and drops empty ones', () {
    final vm = ItineraryViewModel();
    vm.save('t1', const [
      ItineraryDay(title: 'Start'),
      ItineraryDay(),
      ItineraryDay(notes: 'Rest'),
    ]);
    expect(vm.daysFor('t1').length, 2);
    vm.save('t1', const [ItineraryDay()]);
    expect(vm.hasItinerary('t1'), isFalse);
  });

  testWidgets('user writes a two-day itinerary and sees it on the trail',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final vm = ItineraryViewModel();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: vm,
      child: const MaterialApp(home: TrailDetailScreen(trail: _trail)),
    ));

    await tester.ensureVisible(find.text('Plan itinerary'));
    await tester.tap(find.text('Plan itinerary'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('day-title-0')), 'Nayapul');
    await tester.tap(find.byKey(const Key('add-day')));
    await tester.pump();
    expect(find.text('Day 2'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('day-title-1')), 'Ghorepani');

    await tester.tap(find.text('Save itinerary'));
    await tester.pumpAndSettle();

    expect(vm.daysFor('t1').map((d) => d.title), ['Nayapul', 'Ghorepani']);
    expect(find.text('Day 1: Nayapul'), findsOneWidget);
    expect(find.text('Edit itinerary'), findsOneWidget);
  });
}
