import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../model/trip_model.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import '../widgets/pill_badge.dart';
import 'itinerary_screen.dart';

/// US39: the user's upcoming trips. Tap a card to open its itinerary.
class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _error = 'Please log in to see your trips.');
      return;
    }
    final tripVm = context.read<TripViewModel>();
    final trailVm = context.read<TrailViewModel>();
    setState(() => _error = null);
    try {
      // Trail names come from TrailViewModel, so make sure they are loaded.
      if (trailVm.allTrails.isEmpty) await trailVm.loadTrails();
      await tripVm.listUpcomingTrips(uid);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not load your trips. Please try again.');
      }
    }
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripViewModel>();
    final trails = context.watch<TrailViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        title: Text('My Trips', style: AppTextStyles.pageTitle),
      ),
      body: _body(trips, trails),
    );
  }

  Widget _body(TripViewModel trips, TrailViewModel trails) {
    if (_error != null) {
      return _message(
        icon: Icons.error_outline,
        text: _error!,
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (trips.isLoading && trips.upcomingTrips.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (trips.upcomingTrips.isEmpty) {
      return _message(
        icon: Icons.luggage_outlined,
        text: 'No upcoming trips yet.\nPlan one from a trail to see it here.',
      );
    }

    final sorted = [...trips.upcomingTrips]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _load,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: sorted.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final trip = sorted[i];
          String trailName = 'Unknown trail';
          for (final t in trails.allTrails) {
            if (t.id == trip.trailId) trailName = t.name;
          }
          return _TripCard(
            trip: trip,
            trailName: trailName,
            dates: '${_date(trip.startDate)} – ${_date(trip.endDate)}',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ItineraryScreen(trip: trip)),
            ),
          );
        },
      ),
    );
  }

  Widget _message({required IconData icon, required String text, Widget? action}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: AppTextStyles.body),
            if (action != null) ...[const SizedBox(height: 8), action],
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({
    required this.trip,
    required this.trailName,
    required this.dates,
    required this.onTap,
  });

  final TripModel trip;
  final String trailName;
  final String dates;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final days = trip.endDate.difference(trip.startDate).inDays + 1;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.tripName, style: AppTextStyles.cardTitle),
                    const SizedBox(height: 4),
                    Text(trailName, style: AppTextStyles.highlight),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: AppColors.outline),
                        const SizedBox(width: 6),
                        Flexible(child: Text(dates, style: AppTextStyles.caption)),
                        const SizedBox(width: 8),
                        PillBadge(
                          text: '$days day${days == 1 ? '' : 's'}',
                          background: AppColors.neutralPill,
                          textColor: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.outline),
            ],
          ),
        ),
      ),
    );
  }
}
