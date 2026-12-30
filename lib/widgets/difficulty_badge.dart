import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'pill_badge.dart';

/// Easy = green, Moderate = orange, Hard = red.
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge(this.difficulty, {super.key});

  final String difficulty;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (difficulty) {
      'Hard' => (AppColors.errorContainer, AppColors.error),
      'Moderate' => (const Color(0xFFFFE3D6), AppColors.rust),
      _ => (AppColors.mint, AppColors.accentText),
    };
    return PillBadge(text: difficulty, background: bg, textColor: fg);
  }
}
