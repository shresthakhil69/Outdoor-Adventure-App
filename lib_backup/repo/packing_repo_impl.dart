import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/packing_templates.dart';
import '../model/packing_item.dart';
import 'packing_repo.dart';

/// One document per list: `users/{uid}/packingLists/{listId}` with the items
/// in an array. A checklist is a few dozen short lines, so one document is
/// cheaper and simpler than one document per item.
class PackingRepoImpl implements PackingRepo {
  final FirebaseFirestore? _firestore;
  PackingRepoImpl({FirebaseFirestore? firestore}) : _firestore = firestore;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String userId, String listId) =>
      _db.collection('users').doc(userId).collection('packingLists').doc(listId);

  @override
  Future<List<PackingItem>> loadOrCreate(
    String userId,
    String listId, {
    required String templateId,
  }) async {
    final ref = _doc(userId, listId);
    final snap = await ref.get();
    if (snap.exists) {
      final raw = (snap.data()?['items'] ?? const []) as List;
      return [
        for (final m in raw) PackingItem.fromMap(Map<String, dynamic>.from(m as Map)),
      ];
    }
    final items = PackingTemplates.forTemplate(templateId);
    await save(userId, listId, items, templateId: templateId);
    return items;
  }

  @override
  Future<void> save(
    String userId,
    String listId,
    List<PackingItem> items, {
    required String templateId,
  }) {
    return _doc(userId, listId).set({
      'templateId': templateId,
      'items': [for (final i in items) i.toMap()],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
