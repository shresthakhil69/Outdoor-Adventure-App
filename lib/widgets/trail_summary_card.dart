import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../model/trail_model.dart';
import 'pill_badge.dart';

/// US36: small card with the estimated duration and a difficulty badge.
/// Drop it on any trail or detail screen: `TrailSummaryCard(trail: trail)`.
class TrailSummaryCard extends StatelessWidget {
  const TrailSummaryCard({super.key, required this.trail});

  final TrailModel trail;

  /// Badge colours for each difficulty level.
  static (Color background, Color text) difficultyColors(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return (AppColors.mint, AppColors.accentText);
      case 'Moderate':
        return (const Color(0xFFFFE3D6), AppColors.rust);
      case 'Hard':
        return (AppColors.errorContainer, AppColors.error);
      default:
        return (AppColors.neutralPill, AppColors.textSecondary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeText) = difficultyColors(trail.difficulty);
    final description = trail.difficultyDescription;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Estimated duration', style: AppTextStyles.caption),
                    Text(
                      trail.durationLabel,
                      key: const Key('trailSummaryDuration'),
                      style: AppTextStyles.cardTitle,
                    ),
                  ],
                ),
              ),
              PillBadge(
                key: const Key('trailSummaryDifficulty'),
                text: trail.difficulty,
                background: badgeBg,
                textColor: badgeText,
              ),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(description, style: AppTextStyles.body14),
          ],
        ],
      ),
    );
  }
}
