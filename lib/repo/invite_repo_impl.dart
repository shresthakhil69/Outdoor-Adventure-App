import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../model/invite_model.dart';
import 'invite_repo.dart';
import 'user_directory_repo.dart';

class InviteRepoImpl implements InviteRepo {
  final FirebaseFirestore? _firestore;
  final UserDirectoryRepo _directory;

  InviteRepoImpl({FirebaseFirestore? firestore, UserDirectoryRepo? directory})
      : _firestore = firestore,
        _directory = directory ?? UserDirectoryRepo(firestore: firestore);

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _invites =>
      _db.collection('invites');

  @override
  Future<void> sendInvite(InviteModel invite) async {
    String? inviteeUid;
    try {
      inviteeUid = await _directory.lookup(invite.id);
    } catch (e) {
      debugPrint('invite lookup failed, saving without invitee: $e');
    }
    final saved = invite.copyWith(inviteeUid: inviteeUid);

    final ref = _invites.doc(saved.docId);
    final existing = await ref.get();
    if (existing.exists) {
      // Declined before: the organizer cannot flip a status back, so the old
      // invite is deleted and a fresh pending one is written.
      await ref.delete();
    }
    await ref.set(saved.toMap());
  }

  @override
  Future<List<InviteModel>> getInvitesForTrip(
      String ownerId, String tripId) async {
    final snap = await _invites
        .where('ownerId', isEqualTo: ownerId)
        .where('tripId', isEqualTo: tripId)
        .get();
    final list = snap.docs.map((d) => InviteModel.fromMap(d.data())).toList()
      ..sort((a, b) => a.invitedAt.compareTo(b.invitedAt));
    return list;
  }

  @override
  Future<List<InviteModel>> getPendingInvitesForUser(String uid) async {
    final snap = await _invites
        .where('inviteeUid', isEqualTo: uid)
        .where('status', isEqualTo: InviteStatus.pending.name)
        .get();
    return snap.docs.map((d) => InviteModel.fromMap(d.data())).toList();
  }

  @override
  Future<void> respond(InviteModel invite, {required bool accept}) {
    return _invites.doc(invite.docId).update({
      'status': (accept ? InviteStatus.accepted : InviteStatus.declined).name,
      'respondedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> removeInvite(InviteModel invite) =>
      _invites.doc(invite.docId).delete();
}
