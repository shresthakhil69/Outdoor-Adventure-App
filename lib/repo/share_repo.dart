import 'package:cloud_firestore/cloud_firestore.dart';

/// Documents in `shares/{id}`. Anyone with the id can read one while active.
class ShareRepo {
  CollectionReference<Map<String, dynamic>> get _shares =>
      FirebaseFirestore.instance.collection('shares');

  static const _wait = Duration(seconds: 10);

  Future<String> create(Map<String, dynamic> data) async {
    final doc = _shares.doc();
    try {
      await doc.set({
        ...data,
        'active': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(_wait);
    } catch (_) {
      doc.delete().ignore(); // do not let a queued write start sharing later
      rethrow;
    }
    return doc.id;
  }

  Future<void> move(String id, double lat, double lng) => _shares.doc(id).update(
      {'lat': lat, 'lng': lng, 'updatedAt': FieldValue.serverTimestamp()});

  Future<void> stop(String id) =>
      _shares.doc(id).update({'active': false}).timeout(_wait);

  Stream<QuerySnapshot<Map<String, dynamic>>> active(String uid) => _shares
      .where('ownerId', isEqualTo: uid)
      .where('active', isEqualTo: true)
      .snapshots();
}
