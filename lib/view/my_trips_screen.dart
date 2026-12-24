import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../model/trail_model.dart';
import '../model/trip_model.dart';
import '../utils/current_user.dart';
import '../viewmodel/share_view_model.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import '../widgets/primary_button.dart';
import 'create_trip_screen.dart';

/// S10 My trips (US39): upcoming trips in one list, sorted by date.
/// Edit the notes, delete with a confirmation, or press Start trip.
class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  late final String _uid = currentUserId();

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TripViewModel>().listUpcomingTrips(_uid);
      final trails = context.read<TrailViewModel>();
      if (trails.allTrails.isEmpty) trails.loadTrails();
    });
  }

  String _day(DateTime d) =>
      '${_weekdays[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';

  String _when(BuildContext context, TripModel t) {
    final s = t.startDate;
    final e = t.endDate;
    final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
    if (sameDay) {
      final from = TimeOfDay.fromDateTime(s).format(context);
      final to = TimeOfDay.fromDateTime(e).format(context);
      return '${_day(s)}  â€¢  $from - $to';
    }
    return '${_day(s)} - ${_day(e)}';
  }

  String _destination(List<TrailModel> trails, TripModel t) {
    for (final tr in trails) {
      if (tr.id == t.trailId) return tr.region.isEmpty ? tr.name : tr.region;
    }
    return 'Destination not set';
  }

  Future<void> _confirmDelete(TripModel trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('"${trip.tripName}" will be removed from My trips.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context
        .read<TripViewModel>()
        .deleteTrip(tripId: trip.id, userId: _uid);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Trip deleted')));
  }

  Future<void> _edit(TripModel trip) async {
    final controller = TextEditingController(text: trip.itineraryNotes);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit trip notes'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'Route, overnight stops, reminders...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    final text = controller.text.trim();
    controller.dispose();
    if (saved != true || !mounted) return;
    await context.read<TripViewModel>().updateItinerary(
          tripId: trip.id,
          userId: _uid,
          itineraryNotes: text,
        );
  }

  void _start(TripModel trip) {
    // S11 Activity tracking is not built yet. Open it from here later.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Starting "${trip.tripName}" - activity tracking is coming soon.'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripViewModel>();
    final trails = context.watch<TrailViewModel>().allTrails;
    final trips = [...vm.upcomingTrips]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text('My trips', style: AppTextStyles.pageTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CreateTripScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: trips.isEmpty
          ? _buildEmpty(vm.isLoading)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: trips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final trip = trips[i];
                return _TripCard(
                  trip: trip,
                  destination: _destination(trails, trip),
                  when: _when(context, trip),
                  onEdit: () => _edit(trip),
                  onDelete: () => _confirmDelete(trip),
                  onStart: () => _start(trip),
                  onShare: () =>
                      _shareRoute(trip, _destination(trails, trip)),
                );
              },
            ),
    );
  }

  /// US52: ask for the return time, then send a link to the route.
  Future<void> _shareRoute(TripModel trip, String destination) async {
    final time = await showTimePicker(
      context: context,
      helpText: 'Expected return time on the last day',
      initialTime: const TimeOfDay(hour: 17, minute: 0),
    );
    if (time == null || !mounted) return;
    final end = trip.endDate;
    final messenger = ScaffoldMessenger.of(context);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Log in to share a route')));
      return;
    }
    try {
      final id = await context.read<ShareViewModel>().repo.create({
        'ownerId': user.uid,
        'ownerName': user.displayName ?? 'A Yak & Trail user',
        'type': 'route',
        'tripName': trip.tripName,
        'trail': destination,
        'startDate': trip.startDate,
        'endDate': trip.endDate,
        'returnAt':
            DateTime(end.year, end.month, end.day, time.hour, time.minute),
        'itinerary': trip.itineraryNotes,
      });
      await SharePlus.instance
          .share(ShareParams(text: 'My planned route:\n${shareLink(id)}'));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Could not share. Check your internet.')));
    }
  }

  Widget _buildEmpty(bool loading) {
    if (loading) return const Center(child: CircularProgressIndicator());
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_note_outlined,
                size: 48, color: AppColors.outline),
            const SizedBox(height: 12),
            Text('No upcoming trips', style: AppTextStyles.cardTitle),
            const SizedBox(height: 4),
            Text(
              'Plan a day hike or a weekend ride and it will appear here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body14,
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.destination,
    required this.when,
    required this.onEdit,
    required this.onDelete,
    required this.onStart,
    required this.onShare,
  });

  final TripModel trip;
  final String destination;
  final String when;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onStart;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(trip.tripName, style: AppTextStyles.cardTitle),
              ),
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.place_outlined,
                  size: 16, color: AppColors.outline),
              const SizedBox(width: 4),
              Expanded(child: Text(destination, style: AppTextStyles.body14)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 16, color: AppColors.outline),
              const SizedBox(width: 4),
              Expanded(child: Text(when, style: AppTextStyles.body14)),
            ],
          ),
          if (trip.itineraryNotes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              trip.itineraryNotes,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
          ],
          const SizedBox(height: 12),
          PrimaryButton(label: 'Start trip', onPressed: onStart),
          TextButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share route'),
          ),
        ],
      ),
    );
  }
}
