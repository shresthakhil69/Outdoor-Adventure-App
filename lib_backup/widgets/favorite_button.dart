<<<<<<< HEAD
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
=======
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
>>>>>>> ff3c5bf075261693d15c264739a095939333978f
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
<<<<<<< HEAD
            size: 20,
            color: saved ? const Color(0xFFD32F2F) : AppColors.onSurfaceVariant,
=======
            size: size * 0.55,
            color: saved ? AppColors.rust : AppColors.textBody,
>>>>>>> ff3c5bf075261693d15c264739a095939333978f
          ),
        ),
      ),
    );
  }
}
