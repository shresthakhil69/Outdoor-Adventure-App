import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/invite_validator.dart';

/// Lets an invite find the person it is for.
///
/// `userDirectory/{key}` holds `{uid}` where key is a normalized username
/// ("sita_g") or phone ("+9779841234567"). Nobody can list the collection,
/// only look up a key they already know.
///
/// Call [registerContacts] after sign-up or when the user edits their profile.
class UserDirectoryRepo {
  final FirebaseFirestore? _firestore;
  UserDirectoryRepo({FirebaseFirestore? firestore}) : _firestore = firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  /// Returns the uid for a username or phone as typed, or null.
  Future<String?> lookup(String raw) async {
    final doc =
        await _db.collection('userDirectory').doc(InviteValidator.normalize(raw)).get();
    if (!doc.exists) return null;
    return doc.data()?['uid'] as String?;
  }

  /// Claims a username and/or phone for [uid]. Returns the keys that are
  /// already taken by somebody else.
  Future<List<String>> registerContacts(String uid,
      {String? username, String? phone}) async {
    final taken = <String>[];
    for (final raw in [username, phone]) {
      if (raw == null || raw.trim().isEmpty) continue;
      final key = InviteValidator.normalize(raw);
      final ref = _db.collection('userDirectory').doc(key);
      final existing = await ref.get();
      if (existing.exists && existing.data()?['uid'] != uid) {
        taken.add(key);
        continue;
      }
      await ref.set({'uid': uid, 'updatedAt': FieldValue.serverTimestamp()});
    }
    return taken;
  }
}
