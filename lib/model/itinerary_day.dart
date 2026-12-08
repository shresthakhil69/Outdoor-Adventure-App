/// One day of a trip plan: a short title (e.g. "Lukla to Phakding") and notes.
class ItineraryDay {
  final String title;
  final String notes;

  const ItineraryDay({this.title = '', this.notes = ''});

  bool get isEmpty => title.trim().isEmpty && notes.trim().isEmpty;

  ItineraryDay copyWith({String? title, String? notes}) =>
      ItineraryDay(title: title ?? this.title, notes: notes ?? this.notes);
}
