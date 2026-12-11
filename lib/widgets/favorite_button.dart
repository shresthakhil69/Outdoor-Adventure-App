import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../utils/current_user.dart';
import '../viewmodel/favorite_view_model.dart';

/// Round heart button. Tap to save a trail to "Saved places", tap again to remove.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.trailId, this.size = 36});

  final String trailId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoriteViewModel>();
    final saved = favs.isFavorite(trailId);

    return Material(
      color: const Color(0xE6F8FAF6),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => favs.toggleFavorite(currentUserId(), trailId),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            size: 20,
            color: saved ? const Color(0xFFD32F2F) : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
