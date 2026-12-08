import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/trail_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodel/itinerary_view_model.dart';
import '../widgets/app_image.dart';
import '../widgets/primary_button.dart';
import 'itinerary_screen.dart';

/// Everything we know about one trail. Opened by tapping a card on Home.
class TrailDetailScreen extends StatelessWidget {
  final TrailModel trail;
  const TrailDetailScreen({super.key, required this.trail});

  @override
  Widget build(BuildContext context) {
    final days = context.watch<ItineraryViewModel>().daysFor(trail.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(trail.name, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(height: 220, child: AppImage(trail.imageUrl ?? '')),
          ),
          const SizedBox(height: 16),
          Text(trail.name, style: AppTextStyles.pageTitle),
          if (trail.subtitle.isNotEmpty) Text(trail.subtitle),
          const SizedBox(height: 12),
          _row('Difficulty', trail.difficulty),
          if (trail.difficultyDescription.isNotEmpty)
            Text(
              trail.difficultyDescription,
              textAlign: TextAlign.right,
              style: AppTextStyles.body14,
            ),
          _row('Activity', trail.activity),
          if (trail.region.isNotEmpty) _row('Region', trail.region),
          _row('Distance', trail.distanceLabel),
          _row('Elevation gain', trail.elevationLabel),
          _row('Highest point', '${trail.maxElevationM.round()} m'),
          _row('Estimated duration', trail.durationLabel),
          _row('Rating', '${trail.ratingLabel} (${trail.reviewsLabel} reviews)'),
          if (trail.tags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final t in trail.tags) Chip(label: Text(t))],
            ),
          ],
          if (trail.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('About this trail', style: AppTextStyles.cardTitle),
            const SizedBox(height: 8),
            Text(trail.description, style: AppTextStyles.body14),
          ],
          const SizedBox(height: 20),
          if (days.isNotEmpty) ...[
            Text('Your itinerary', style: AppTextStyles.cardTitle),
            const SizedBox(height: 8),
            for (var i = 0; i < days.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Day ${i + 1}${days[i].title.isEmpty ? '' : ': ${days[i].title}'}',
                      style: AppTextStyles.cardTitle,
                    ),
                    if (days[i].notes.isNotEmpty)
                      Text(days[i].notes, style: AppTextStyles.body14),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
          PrimaryButton(
            label: days.isEmpty ? 'Plan itinerary' : 'Edit itinerary',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ItineraryScreen(trail: trail)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.labelSmall)),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: AppTextStyles.cardTitle,
              ),
            ),
          ],
        ),
      );
}
