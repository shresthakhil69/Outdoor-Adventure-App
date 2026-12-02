import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/trail_model.dart';
import 'trail_repo.dart';

/// Reads and writes the `trails` collection in Firestore.
class TrailRepoImplement implements TrailRepo {
  final CollectionReference<Map<String, dynamic>> _col =
  FirebaseFirestore.instance.collection('trails');

  @override
  Future<List<TrailModel>> getAllTrails() async {
    final snap = await _col.get();
    return snap.docs.map((d) => TrailModel.fromMap(d.id, d.data())).toList();
  }

  @override
  Future<void> seedTrails(List<TrailModel> trails) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final t in trails) {
      batch.set(_col.doc(t.id), t.toMap());
    }
    await batch.commit();
  }
}
