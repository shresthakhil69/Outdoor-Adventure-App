import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/marker_model.dart';
import 'marker_repo.dart';

class MarkerRepoImplement implements MarkerRepo {
  final FirebaseFirestore _firestore;

  MarkerRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final List<MarkerModel> _localMarkers = [
    const MarkerModel(
      id: 'thorong_la',
      trailId: 'annapurna_circuit',
      title: 'Thorong La High Pass',
      description: 'Highest pass point at 5,416 meters above sea level.',
      latitude: 28.7941,
      longitude: 83.9353,
      type: 'peak',
    ),
    const MarkerModel(
      id: 'muktinath_temple',
      trailId: 'annapurna_circuit',
      title: 'Muktinath Sacred Temple',
      description: 'Sacred pilgrimage site for Hindus and Buddhists.',
      latitude: 28.8169,
      longitude: 83.8722,
      type: 'viewpoint',
    ),
  ];

  @override
  Future<List<MarkerModel>> getMarkersForTrail(String trailId) async {
    try {
      final snapshot = await _firestore
          .collection('markers')
          .where('trailId', isEqualTo: trailId)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => MarkerModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    return _localMarkers.where((m) => m.trailId == trailId).toList();
  }

  @override
  Future<void> addMarker(MarkerModel marker) async {
    try {
      await _firestore
          .collection('markers')
          .doc(marker.id)
          .set(marker.toMap());
    } catch (_) {}

    _localMarkers.add(marker);
  }
}
