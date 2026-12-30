import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/trail_model.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../utils/current_user.dart';
import '../utils/ride_estimate.dart';
import '../view/my_trips_screen.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import 'planning_card.dart';
import 'primary_button.dart';

/// US38: plan a weekend ride. Pick a cycling route and a start time,
/// see the estimated ride time and the time you will be back.
class WeekendRideCard extends StatefulWidget {
  const WeekendRideCard({super.key, this.onPlanned});

  /// Called with the new trip id after the ride is saved.
  final ValueChanged<String>? onPlanned;

  @override
  State<WeekendRideCard> createState() => _WeekendRideCardState();
}

class _WeekendRideCardState extends State<WeekendRideCard> {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String? _routeId;
  late DateTime _date = _nextSaturday();
  TimeOfDay _time = const TimeOfDay(hour: 7, minute: 0);

  // Default average speed. Replace with the rider's real average
  // from his profile stats (US08) once that exists.
  double _speed = 18;

  bool _saving = false;
  String? _error;

  static DateTime _nextSaturday() {
    final now = DateTime.now();
    final days = (DateTime.saturday - now.weekday) % 7;
    return DateTime(now.year, now.month, now.day).add(Duration(days: days));
  }

  DateTime get _start =>
      DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  String _dateLabel(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(first) ? first : _date,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _error = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
        _error = null;
      });
    }
  }

  Future<void> _plan(TrailModel trail) async {
    if (_start.isBefore(DateTime.now())) {
      setState(() => _error = 'Pick a start time in the future');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final trip = context.read<TripViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final tripId = await trip.planWeekendRide(
        userId: currentUserId(),
        routeId: trail.id,
        routeName: trail.name,
        startTime: _start,
        routeDistanceKm: trail.distanceKm,
        avgSpeedKmh: _speed,
      );
      // Friends invited before saving now belong to this ride.
      trip.moveInvites(TripViewModel.draftTripId, tripId);
      widget.onPlanned?.call(tripId);
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Ride planned and saved to My trips.'),
          action: SnackBarAction(
            label: 'View',
            onPressed: () => navigator.push(
              MaterialPageRoute(builder: (_) => const MyTripsScreen()),
            ),
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not plan the ride. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final routes = context
        .watch<TrailViewModel>()
        .allTrails
        .where((t) => t.activity == 'Cycling')
        .toList();

    final TrailModel? selected =
        routes.where((t) => t.id == _routeId).firstOrNull;

    return PlanningCard(
      icon: Icons.directions_bike,
      title: 'Plan a weekend ride',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (routes.isEmpty)
            Text('No cycling routes available yet.', style: AppTextStyles.body14)
          else
            DropdownMenu<String>(
              expandedInsets: EdgeInsets.zero,
              label: const Text('Cycling route'),
              initialSelection: _routeId,
              dropdownMenuEntries: [
                for (final t in routes)
                  DropdownMenuEntry<String>(
                    value: t.id,
                    label: '${t.name} - ${t.distanceLabel}',
                  ),
              ],
              onSelected: (id) => setState(() {
                _routeId = id;
                _error = null;
              }),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(_dateLabel(_date)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(_time.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Average speed: ${_speed.round()} km/h',
              style: AppTextStyles.caption),
          Slider(
            value: _speed,
            min: 8,
            max: 40,
            divisions: 32,
            label: '${_speed.round()} km/h',
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _speed = v),
          ),
          if (selected != null) _EstimateBox(
            trail: selected,
            start: _start,
            speed: _speed,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
            label: _saving ? 'Saving...' : 'Plan ride',
            onPressed: (selected == null || _saving) ? null : () => _plan(selected),
          ),
        ],
      ),
    );
  }
}

class _EstimateBox extends StatelessWidget {
  const _EstimateBox({
    required this.trail,
    required this.start,
    required this.speed,
  });

  final TrailModel trail;
  final DateTime start;
  final double speed;

  @override
  Widget build(BuildContext context) {
    final duration = estimateRideDuration(trail.distanceKm, speed);
    final end = start.add(duration);
    final nextDay = end.day != start.day;
    final back = TimeOfDay.fromDateTime(end).format(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${trail.distanceLabel} at ${speed.round()} km/h',
              style: AppTextStyles.caption),
          const SizedBox(height: 4),
          Text('Ride time about ${formatDuration(duration)}',
              style: AppTextStyles.cardTitle),
          Text(
            'Back around $back${nextDay ? ' (next day)' : ''}',
            style: AppTextStyles.body14,
          ),
        ],
      ),
    );
  }
}
