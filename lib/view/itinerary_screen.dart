import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../model/trail_model.dart';
import '../model/trip_model.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import '../widgets/primary_button.dart';
import '../widgets/trail_summary_card.dart';

/// Itinerary notes are saved as one string: an optional general part,
/// then "Day 1: ...", "Day 2: ..." blocks.
final RegExp _dayMarker = RegExp(r'^Day (\d+): ?', multiLine: true);

/// Splits saved notes into (general notes, one text per day).
/// Text before the first "Day N:" marker is returned as general notes.
({String general, List<String> days}) parseItineraryNotes(
    String notes, int dayCount) {
  final days = List<String>.filled(dayCount, '');
  final matches = _dayMarker.allMatches(notes).toList();
  if (matches.isEmpty) return (general: notes.trim(), days: days);

  final general = notes.substring(0, matches.first.start).trim();
  for (var i = 0; i < matches.length; i++) {
    final end = i + 1 < matches.length ? matches[i + 1].start : notes.length;
    final dayNo = int.parse(matches[i].group(1)!);
    final text = notes.substring(matches[i].end, end).trim();
    if (dayNo >= 1 && dayNo <= dayCount) {
      days[dayNo - 1] = text;
    } else if (text.isNotEmpty) {
      // A day outside the trip dates: keep it, never lose the user's text.
      return (
        general: [general, 'Day $dayNo: $text'].where((s) => s.isNotEmpty).join('\n'),
        days: days,
      );
    }
  }
  return (general: general, days: days);
}

/// Opposite of [parseItineraryNotes]. Empty days are skipped.
String buildItineraryNotes(String general, List<String> days) {
  final parts = <String>[];
  if (general.trim().isNotEmpty) parts.add(general.trim());
  for (var i = 0; i < days.length; i++) {
    if (days[i].trim().isNotEmpty) parts.add('Day ${i + 1}: ${days[i].trim()}');
  }
  return parts.join('\n');
}

int tripDayCount(TripModel trip) {
  final start = DateTime(
      trip.startDate.year, trip.startDate.month, trip.startDate.day);
  final end = DateTime(trip.endDate.year, trip.endDate.month, trip.endDate.day);
  final days = end.difference(start).inDays + 1;
  return days.clamp(1, 30);
}

/// US32: shows one trip and lets the user edit its day-by-day itinerary.
class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, required this.trip});

  final TripModel trip;

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  late final TextEditingController _general;
  late final List<TextEditingController> _days;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final parsed = parseItineraryNotes(
        widget.trip.itineraryNotes, tripDayCount(widget.trip));
    _general = TextEditingController(text: parsed.general);
    _days = [for (final d in parsed.days) TextEditingController(text: d)];
  }

  @override
  void dispose() {
    _general.dispose();
    for (final c in _days) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      _snack('Please log in to save your itinerary.');
      return;
    }
    final viewModel = context.read<TripViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      await viewModel.updateItinerary(
        tripId: widget.trip.id,
        userId: uid,
        itineraryNotes: buildItineraryNotes(
            _general.text, [for (final c in _days) c.text]),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Itinerary saved')));
      navigator.pop();
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not save. Please try again.')));
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    TrailModel? trail;
    for (final t in context.watch<TrailViewModel>().allTrails) {
      if (t.id == trip.trailId) trail = t;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        title: Text('Itinerary', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(trip.tripName, style: AppTextStyles.profileTitle),
          const SizedBox(height: 4),
          Text(
            '${_date(trip.startDate)} – ${_date(trip.endDate)}',
            style: AppTextStyles.body,
          ),
          if (trail != null) ...[
            const SizedBox(height: 4),
            Text(trail.name, style: AppTextStyles.highlight),
            const SizedBox(height: 16),
            TrailSummaryCard(trail: trail),
          ],
          const SizedBox(height: 24),
          Text('General notes', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 8),
          _field(_general, 'Permits, gear, contacts…',
              key: const Key('itineraryGeneral')),
          for (var i = 0; i < _days.length; i++) ...[
            const SizedBox(height: 20),
            Text('Day ${i + 1}', style: AppTextStyles.sectionTitle),
            const SizedBox(height: 8),
            _field(_days[i], 'Plan for day ${i + 1}',
                key: Key('itineraryDay${i + 1}')),
          ],
          const SizedBox(height: 28),
          PrimaryButton(
            label: _saving ? 'Saving…' : 'Save itinerary',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, {Key? key}) {
    return TextField(
      key: key,
      controller: controller,
      minLines: 2,
      maxLines: 6,
      keyboardType: TextInputType.multiline,
      style: AppTextStyles.body14,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
    );
  }
}
