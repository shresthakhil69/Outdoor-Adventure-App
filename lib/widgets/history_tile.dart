import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/history_view_model.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 14 Dec 2026
String formatActivityDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';

/// 3h 15m, or 45m when under an hour.
String formatActivityDuration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  return hours == 0 ? '${minutes}m' : '${hours}h ${minutes}m';
}

/// One past hike or ride in the history list.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.record, required this.onTap});

  final ActivityRecordModel record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRide = record.type == 'ride';
    final radius = BorderRadius.circular(16);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: AppColors.divider),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.mint,
                child: Icon(
                  isRide ? Icons.directions_bike : Icons.hiking,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(isRide ? 'Ride' : 'Hike',
                        style: AppTextStyles.cardTitle),
                    Text(formatActivityDate(record.startTime),
                        style: AppTextStyles.caption),
                    const SizedBox(height: 4),
                    Text(
                      '${record.distanceKm.toStringAsFixed(1)} km • '
                      '${formatActivityDuration(record.durationSeconds)}',
                      style: AppTextStyles.highlight,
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
