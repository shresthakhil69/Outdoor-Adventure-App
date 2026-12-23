import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:outdoor_adventure/constants/app_colors.dart';
import 'package:provider/provider.dart';

import '../model/expedition_model.dart';
import '../model/trail_model.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../utils/current_user.dart';
import '../viewmodel/favorite_view_model.dart';
import '../viewmodel/trail_view_model.dart';
import '../widgets/difficulty_badge.dart';
import '../widgets/section_header.dart';
import 'expedition_detail_screen.dart';

/// S07 Saved (US20): saved places grouped by activity.
/// Swipe a card to the left to remove it, tap it to open the detail.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late final String _uid = currentUserId();

  static const _icons = {
    'Camping': Icons.change_history_outlined,
    'Hiking': Icons.hiking,
    'Cycling': Icons.directions_bike,
    'Trekking': Icons.terrain,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<FavoriteViewModel>().loadFavorites(_uid);
      final trails = context.read<TrailViewModel>();
      if (trails.allTrails.isEmpty) trails.loadTrails();
    });
  }

  // Featured expeditions on Home that are not in the trail list.
  // They can be saved too, so they must show up here.
  static const _featuredExtras = [
    TrailModel(
      id: 'annapurna',
      name: 'Annapurna Circuit',
      subtitle: 'Manang & Mustang Districts',
      region: 'Western Nepal',
      activity: 'Trekking',
      difficulty: 'Hard',
      distanceKm: 160,
      durationHours: 312,
      elevationGainM: 5000,
      maxElevationM: 5416,
      lat: 28.6,
      lng: 84.0,
    ),
  ];

  List<TrailModel> _withExtras(List<TrailModel> trails) => [
        ...trails,
        for (final extra in _featuredExtras)
          if (!trails.any((t) => t.id == extra.id)) extra,
      ];

  void _open(TrailModel trail) {
    final expedition = trail.id == 'annapurna'
        ? ExpeditionData.annapurna
        : expeditionFromTrail(trail);
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          ExpeditionDetailScreen(expedition: expedition, trailId: trail.id),
    ));
  }

  void _remove(TrailModel trail) {
    final favs = context.read<FavoriteViewModel>();
    favs.removeFavorite(_uid, trail.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${trail.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => favs.addFavorite(_uid, trail.id),
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoriteViewModel>();
    final trails = context.watch<TrailViewModel>();
    final groups = favs.groupedByActivity(_withExtras(trails.allTrails));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text('Saved places', style: AppTextStyles.pageTitle),
      ),
      body: groups.isEmpty
          ? _buildEmpty(favs.isLoading || trails.isLoading)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text('Swipe left on a place to remove it.',
                    style: AppTextStyles.caption),
                const SizedBox(height: 12),
                for (final entry in groups.entries) ...[
                  SectionHeader(
                    icon: _icons[entry.key] ?? Icons.place_outlined,
                    title: entry.key,
                    trailing: Text('${entry.value.length}',
                        style: AppTextStyles.caption),
                  ),
                  const SizedBox(height: 8),
                  for (final trail in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SavedCard(
                        trail: trail,
                        onTap: () => _open(trail),
                        onRemoved: () => _remove(trail),
                      ),
                    ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
    );
  }

  Widget _buildEmpty(bool loading) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_border,
                size: 48, color: AppColors.outline),
            const SizedBox(height: 12),
            Text('No saved places yet', style: AppTextStyles.cardTitle),
            const SizedBox(height: 4),
            Text(
              'Save a trail from the trail screen and it will show up here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body14,
            ),
            // Debug builds only: fills the screen so you can test it before
            // the save button (US18) exists. Delete when US18 is merged.
            if (kDebugMode) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  final favs = context.read<FavoriteViewModel>();
                  for (final id in const [
                    'panchase', // Camping
                    'sarangkot', // Hiking
                    'phewa-ridge', // Cycling
                    'poon-hill', // Trekking
                  ]) {
                    favs.addFavorite(_uid, id);
                  }
                },
                child: const Text('Add demo places (debug only)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({
    required this.trail,
    required this.onTap,
    required this.onRemoved,
  });

  final TrailModel trail;
  final VoidCallback onTap;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(trail.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemoved(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.error),
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trail.name, style: AppTextStyles.cardTitle),
                      const SizedBox(height: 2),
                      Text(trail.region, style: AppTextStyles.body14),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DifficultyBadge(trail.difficulty),
                          Text('${trail.distanceLabel}  â€¢  ${trail.durationLabel}',
                              style: AppTextStyles.caption),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
