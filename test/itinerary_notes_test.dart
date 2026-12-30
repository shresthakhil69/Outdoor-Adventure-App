import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/view/itinerary_screen.dart';

void main() {
  test('notes round-trip through days', () {
    const notes = 'Bring permits\nDay 1: Drive to start\nDay 3: Summit push';
    final parsed = parseItineraryNotes(notes, 3);
    expect(parsed.general, 'Bring permits');
    expect(parsed.days, ['Drive to start', '', 'Summit push']);
    expect(buildItineraryNotes(parsed.general, parsed.days), notes);
  });

  test('plain notes without day markers stay as general notes', () {
    final parsed = parseItineraryNotes('Weekend ride • 40km', 2);
    expect(parsed.general, 'Weekend ride • 40km');
    expect(parsed.days, ['', '']);
  });

  test('empty notes build an empty string', () {
    expect(buildItineraryNotes('', ['', '']), '');
  });
}
