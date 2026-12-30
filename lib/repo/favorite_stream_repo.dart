import 'package:cloud_firestore/cloud_firestore.dart';

/// Live favorite state for one trail: users/{uid}/favorites/{trailId}.
/// The Firestore listener keeps the heart correct after an app restart.
class FavoriteStreamRepo {
  final FirebaseFirestore? _injected;
  FavoriteStreamRepo({FirebaseFirestore? firestore}) : _injected = firestore;

  FirebaseFirestore get _firestore => _injected ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid, String trailId) =>
      _firestore.collection('users').doc(uid).collection('favorites').doc(trailId);

  /// true while the document exists.
  Stream<bool> watchIsFavorite(String uid, String trailId) =>
      _doc(uid, trailId).snapshots().map((s) => s.exists);

  /// Throws if the write fails, so the screen can tell the user.
  Future<void> setFavorite(String uid, String trailId, bool favorite) {
    if (favorite) {
      return _doc(uid, trailId).set({
        'userId': uid,
        'trailId': trailId,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
    return _doc(uid, trailId).delete();
  }
}
