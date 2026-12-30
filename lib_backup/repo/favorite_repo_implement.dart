import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/favorite_model.dart';
import 'favorite_repo.dart';

class FavoriteRepoImplement implements FavoriteRepo {
  final FirebaseFirestore _firestore;

  FavoriteRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final Map<String, Set<String>> _localFavorites = {};

  @override
  Future<void> addFavorite(String userId, String trailId) async {
    try {
      final docRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(trailId);

      await docRef.set({
        'userId': userId,
        'trailId': trailId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}

    _localFavorites.putIfAbsent(userId, () => {}).add(trailId);
  }

  @override
  Future<void> removeFavorite(String userId, String trailId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(trailId)
          .delete();
    } catch (_) {}

    _localFavorites[userId]?.remove(trailId);
  }

  @override
  Future<bool> isFavorite(String userId, String trailId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .doc(trailId)
          .get();
      if (doc.exists) return true;
    } catch (_) {}

    return _localFavorites[userId]?.contains(trailId) ?? false;
  }

  @override
  Future<List<FavoriteModel>> getFavorites(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('favorites')
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => FavoriteModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    final trailIds = _localFavorites[userId] ?? {};
    return trailIds
        .map((tid) => FavoriteModel(
              id: tid,
              userId: userId,
              trailId: tid,
              addedAt: DateTime.now(),
            ))
        .toList();
  }
}
