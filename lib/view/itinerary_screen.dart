import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/itinerary_day.dart';
import '../model/trail_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodel/itinerary_view_model.dart';
import '../widgets/primary_button.dart';

/// Lets the user write their trek plan one day at a time.
class ItineraryScreen extends StatefulWidget {
  final TrailModel trail;
  const ItineraryScreen({super.key, required this.trail});

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _DayControllers {
  final TextEditingController title;
  final TextEditingController notes;
  _DayControllers(ItineraryDay d)
      : title = TextEditingController(text: d.title),
        notes = TextEditingController(text: d.notes);

  ItineraryDay toDay() =>
      ItineraryDay(title: title.text.trim(), notes: notes.text.trim());

  void dispose() {
    title.dispose();
    notes.dispose();
  }
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  late final List<_DayControllers> _days;

  @override
  void initState() {
    super.initState();
    final saved = context.read<ItineraryViewModel>().daysFor(widget.trail.id);
    _days = [
      for (final d in saved) _DayControllers(d),
      if (saved.isEmpty) _DayControllers(const ItineraryDay()),
    ];
  }

  @override
  void dispose() {
    for (final d in _days) {
      d.dispose();
    }
    super.dispose();
  }

  void _addDay() => setState(() => _days.add(_DayControllers(const ItineraryDay())));

  void _removeDay(int i) {
    if (_days.length == 1) {
      _days.first.title.clear();
      _days.first.notes.clear();
      setState(() {});
      return;
    }
    setState(() => _days.removeAt(i).dispose());
  }

  void _save() {
    context
        .read<ItineraryViewModel>()
        .save(widget.trail.id, [for (final d in _days) d.toDay()]);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Itinerary saved')));
    Navigator.pop(context);
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Plan itinerary'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(widget.trail.name, style: AppTextStyles.pageTitle),
          const SizedBox(height: 4),
          Text(
            'Suggested duration: ${widget.trail.durationLabel}',
            style: AppTextStyles.labelSmall,
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _days.length; i++) _dayCard(i),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            key: const Key('add-day'),
            onPressed: _addDay,
            icon: const Icon(Icons.add),
            label: const Text('Add day'),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Save itinerary', onPressed: _save),
        ],
      ),
    );
  }

  Widget _dayCard(int i) {
    final d = _days[i];
    return Container(
      key: ObjectKey(d),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Day ${i + 1}', style: AppTextStyles.cardTitle),
              ),
              IconButton(
                tooltip: 'Remove day ${i + 1}',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _removeDay(i),
              ),
            ],
          ),
          TextField(
            key: Key('day-title-$i'),
            controller: d.title,
            decoration: _decoration('Title, e.g. Lukla to Phakding'),
          ),
          const SizedBox(height: 8),
          TextField(
            key: Key('day-notes-$i'),
            controller: d.notes,
            minLines: 2,
            maxLines: 5,
            decoration: _decoration('Plan, stops, stay, food...'),
          ),
        ],
      ),
    );
  }
}
