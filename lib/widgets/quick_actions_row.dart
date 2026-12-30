import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../view/create_trip_screen.dart';
import '../view/my_trips_screen.dart';
import '../view/saved_screen.dart';

/// Row of shortcut buttons for the Home screen:
/// Saved places (US20), Day-hike list (US34), Invite friends (US35),
/// Weekend ride (US38).
class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  void _go(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.bookmark_outline, 'Saved places', const SavedScreen()),
      (Icons.event_note_outlined, 'My trips', const MyTripsScreen()),
      (Icons.hiking, 'Day-hike list', const CreateTripScreen(initialMode: 0)),
      (Icons.group_add_outlined, 'Invite friends', const CreateTripScreen(initialMode: 0)),
      (Icons.directions_bike, 'Weekend ride', const CreateTripScreen(initialMode: 1)),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (icon, label, screen) = actions[i];
          return ActionChip(
            avatar: Icon(icon, size: 18, color: AppColors.primary),
            label: Text(label, style: AppTextStyles.chipLabel),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.divider),
            onPressed: () => _go(context, screen),
          );
        },
      ),
    );
  }
}
