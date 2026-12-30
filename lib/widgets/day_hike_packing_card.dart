import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import 'pill_badge.dart';
import 'planning_card.dart';

/// US34: simple packing list for a day hike.
/// The items change with the trail difficulty and each one can be ticked off.
class DayHikePackingCard extends StatefulWidget {
  const DayHikePackingCard({super.key});

  @override
  State<DayHikePackingCard> createState() => _DayHikePackingCardState();
}

class _DayHikePackingCardState extends State<DayHikePackingCard> {
  static const _levels = ['Easy', 'Moderate', 'Hard'];

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>();
    final hikes = context
        .watch<TrailViewModel>()
        .allTrails
        .where((t) => t.activity == 'Hiking')
        .toList();

    final items = trip.dayHikeChecklist;
    final packed = trip.packedDayHikeCount;
    final progress = items.isEmpty ? 0.0 : packed / items.length;

    return PlanningCard(
      icon: Icons.hiking,
      title: 'Day-hike packing list',
      trailing: PillBadge(
        text: '$packed/${items.length} packed',
        background: AppColors.mint,
        textColor: AppColors.accentText,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceContainer,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          if (hikes.isNotEmpty) ...[
            DropdownMenu<String>(
              expandedInsets: EdgeInsets.zero,
              label: const Text('Pick a trail (optional)'),
              dropdownMenuEntries: [
                for (final t in hikes)
                  DropdownMenuEntry<String>(
                    value: t.id,
                    label: '${t.name} - ${t.difficulty}',
                  ),
              ],
              onSelected: (id) {
                if (id == null) return;
                final trail = hikes.firstWhere((t) => t.id == id);
                trip.setDayHikeDifficulty(trail.difficulty);
              },
            ),
            const SizedBox(height: 12),
          ],
          Text('Trail difficulty', style: AppTextStyles.caption),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final level in _levels)
                ChoiceChip(
                  label: Text(level),
                  selected: trip.dayHikeDifficulty == level,
                  selectedColor: AppColors.mint,
                  onSelected: (_) => trip.setDayHikeDifficulty(level),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: AppColors.primary,
              value: item.isPacked,
              onChanged: (_) => trip.toggleDayHikeItem(item.id),
              title: Text(
                item.name,
                style: AppTextStyles.linkTitle.copyWith(
                  decoration:
                      item.isPacked ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(item.category, style: AppTextStyles.caption),
            ),
        ],
      ),
    );
  }
}
