import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import '../widgets/day_hike_packing_card.dart';
import '../widgets/invite_friends_card.dart';
import '../widgets/weekend_ride_card.dart';

/// S09 Create trip: the parts for US34 (day-hike packing list),
/// US35 (invite friends) and US38 (weekend ride).
///
/// If a teammate already has an S09 screen, do not use this file. Just drop
/// DayHikePackingCard, WeekendRideCard and InviteFriendsCard into it.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.initialMode = 0});

  /// 0 = day hike, 1 = weekend ride
  final int initialMode;

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  late int _mode = widget.initialMode; // 0 = day hike, 1 = weekend ride

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final trails = context.read<TrailViewModel>();
      if (trails.allTrails.isEmpty) trails.loadTrails();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text('Create trip', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Day hike'),
                avatar: const Icon(Icons.hiking, size: 18),
                selected: _mode == 0,
                selectedColor: AppColors.mint,
                onSelected: (_) => setState(() => _mode = 0),
              ),
              ChoiceChip(
                label: const Text('Weekend ride'),
                avatar: const Icon(Icons.directions_bike, size: 18),
                selected: _mode == 1,
                selectedColor: AppColors.mint,
                onSelected: (_) => setState(() => _mode = 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_mode == 0) const DayHikePackingCard() else const WeekendRideCard(),
          const SizedBox(height: 16),
          const InviteFriendsCard(tripId: TripViewModel.draftTripId),
        ],
      ),
    );
  }
}
