import '../model/favorite_model.dart';

abstract class FavoriteRepo {
  Future<void> addFavorite(String userId, String trailId);
  Future<void> removeFavorite(String userId, String trailId);
  Future<bool> isFavorite(String userId, String trailId);
  Future<List<FavoriteModel>> getFavorites(String userId);
}
