import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/history_view_model.dart';
import '../widgets/history_tile.dart';

/// Details of one hike or ride. Expects an ActivityRecordModel as the
/// route argument.
class ActivitySummaryScreen extends StatelessWidget {
  const ActivitySummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final record =
        ModalRoute.of(context)!.settings.arguments as ActivityRecordModel;
    final isRide = record.type == 'ride';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        title: Text('Activity Summary', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // TODO: swap for Akhil's ActivityMetricsCard when it is merged.
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.divider),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(
                    isRide ? Icons.directions_bike : Icons.hiking,
                    size: 40,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 12),
                  _row('Type', isRide ? 'Ride' : 'Hike'),
                  _row('Date', formatActivityDate(record.startTime)),
                  _row('Distance',
                      '${record.distanceKm.toStringAsFixed(1)} km'),
                  _row('Duration',
                      formatActivityDuration(record.durationSeconds)),
                  _row('Average speed',
                      '${record.avgSpeedKmh.toStringAsFixed(1)} km/h'),
                  _row('Max speed',
                      '${record.maxSpeedKmh.toStringAsFixed(1)} km/h'),
                  _row('Elevation gain',
                      '${record.elevationGainM.toStringAsFixed(0)} m'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              // Clears the screens behind, so Back does not return here.
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (route) => false),
              child: Text('Done', style: AppTextStyles.button),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(value, style: AppTextStyles.cardTitle),
        ],
      ),
    );
  }
}
