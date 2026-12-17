import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../viewmodel/favorite_view_model.dart';

/// Heart button for saving a trail (US18).
/// Filled when the trail is in the user's favorites. Put it on the trail card
/// and the map card:  FavoriteButton(trailId: trail.id)
class FavoriteButton extends StatelessWidget {
  final String trailId;
  final double size;

  const FavoriteButton({super.key, required this.trailId, this.size = 36});

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final vm = context.read<FavoriteViewModel>();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please log in to save trails')),
      );
      return;
    }
    try {
      await vm.toggleFavorite(uid, trailId);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not update favorites. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.select<FavoriteViewModel, bool>(
      (vm) => vm.isFavorite(trailId),
    );
    return Material(
      color: Colors.white.withOpacity(0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _toggle(context),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            size: size * 0.55,
            color: saved ? AppColors.rust : AppColors.textBody,
          ),
        ),
      ),
    );
  }
}
