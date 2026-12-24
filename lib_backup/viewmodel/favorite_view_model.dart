import 'package:flutter/material.dart';
import '../model/favorite_model.dart';
import '../model/trail_model.dart';
import '../repo/favorite_repo.dart';
import '../repo/favorite_repo_implement.dart';

class FavoriteViewModel extends ChangeNotifier {
  final FavoriteRepo _favoriteRepo;

  List<FavoriteModel> _favorites = [];
  final Set<String> _favoriteTrailIds = {};
  bool _isLoading = false;

  FavoriteViewModel({FavoriteRepo? favoriteRepo})
      : _favoriteRepo = favoriteRepo ?? FavoriteRepoImplement();

  List<FavoriteModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites(String userId) async {
    _isLoading = true;
    notifyListeners();

    _favorites = await _favoriteRepo.getFavorites(userId);
    _favoriteTrailIds.clear();
    for (final fav in _favorites) {
      _favoriteTrailIds.add(fav.trailId);
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isFavorite(String trailId) {
    return _favoriteTrailIds.contains(trailId);
  }

  /// US20: saved trails grouped by activity, in a fixed order.
  /// Groups with no saved trail are left out.
  static const List<String> activityOrder = [
    'Camping',
    'Hiking',
    'Cycling',
    'Trekking',
  ];

  Map<String, List<TrailModel>> groupedByActivity(List<TrailModel> allTrails) {
    final saved = allTrails.where((t) => isFavorite(t.id)).toList();
    final groups = <String, List<TrailModel>>{};
    for (final activity in activityOrder) {
      final inGroup = saved.where((t) => t.activity == activity).toList();
      if (inGroup.isNotEmpty) groups[activity] = inGroup;
    }
    return groups;
  }

  Future<void> addFavorite(String userId, String trailId) async {
    _favoriteTrailIds.add(trailId);
    notifyListeners();

    await _favoriteRepo.addFavorite(userId, trailId);
    await loadFavorites(userId);
  }

  Future<void> removeFavorite(String userId, String trailId) async {
    _favoriteTrailIds.remove(trailId);
    notifyListeners();

    await _favoriteRepo.removeFavorite(userId, trailId);
    await loadFavorites(userId);
  }

  Future<void> toggleFavorite(String userId, String trailId) async {
    if (isFavorite(trailId)) {
      await removeFavorite(userId, trailId);
    } else {
      await addFavorite(userId, trailId);
    }
  }
}
