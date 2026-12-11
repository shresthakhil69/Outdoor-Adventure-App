import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/marker_model.dart';
import '../model/trail_model.dart';
import 'trail_repo.dart';

class TrailRepoImpl implements TrailRepo {
  final FirebaseFirestore _firestore;

  TrailRepoImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<TrailModel>> getAllTrails() async {
    try {
      final snapshot = await _firestore.collection('trails').get();
      return snapshot.docs
          .map((doc) => TrailModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (_) {
      return _mockTrails;
    }
  }

  @override
  Future<List<TrailModel>> getTrails() async {
    return await getAllTrails();
  }

  @override
  Future<TrailModel?> getTrailById(String id) async {
    try {
      final doc = await _firestore.collection('trails').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return TrailModel.fromMap(doc.id, doc.data()!);
      }
    } catch (_) {}
    try {
      return _mockTrails.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<MarkerModel>> getPointsOfInterest(String trailId) async {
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
    return _mockMarkers.where((m) => m.trailId == trailId).toList();
  }

  @override
  Future<void> seedTrails(List<TrailModel> trails) async {
    for (final t in trails) {
      await _firestore.collection('trails').doc(t.id).set(t.toMap());
    }
  }

  static const List<TrailModel> _mockTrails = [
    TrailModel(
      id: 'annapurna_circuit',
      name: 'Annapurna Circuit & Thorong La Pass',
      subtitle: 'Manang & Mustang Districts • Western Nepal',
      region: 'Mustang & Manang, Nepal',
      activity: 'Trekking',
      difficulty: 'Hard',
      distanceKm: 160.0,
      durationHours: 120.0,
      elevationGainM: 5416.0,
      maxElevationM: 5416.0,
      lat: 28.7941,
      lng: 83.9353,
      rating: 4.9,
      reviewCount: 128,
      description: 'Classic Himalayan trek crossing Thorong La Pass at 5,416m.',
      imageUrl: 'assets/images/login_banner.jpg',
    ),
    TrailModel(
      id: 'everest_base_camp',
      name: 'Everest Base Camp & Kala Patthar',
      subtitle: 'Khumbu Region • Eastern Nepal',
      region: 'Khumbu Region, Nepal',
      activity: 'Trekking',
      difficulty: 'Expert',
      distanceKm: 130.0,
      durationHours: 110.0,
      elevationGainM: 5545.0,
      maxElevationM: 5545.0,
      lat: 27.9958,
      lng: 86.8284,
      rating: 5.0,
      reviewCount: 240,
      description: 'World-famous trek to the foot of Mount Everest.',
      imageUrl: 'assets/images/mountain_hero.jpg',
    ),
    TrailModel(
      id: 'langtang_valley',
      name: 'Langtang Valley & Kyanjin Ri',
      subtitle: 'Rasuwa District • Central Nepal',
      region: 'Rasuwa, Nepal',
      activity: 'Hiking',
      difficulty: 'Moderate',
      distanceKm: 77.0,
      durationHours: 45.0,
      elevationGainM: 4773.0,
      maxElevationM: 4773.0,
      lat: 28.2120,
      lng: 85.5682,
      rating: 4.7,
      reviewCount: 95,
      description: 'Picturesque valley trek with Tamang heritage villages.',
      imageUrl: 'assets/images/mountain_hero.jpg',
    ),
  ];

  static const List<MarkerModel> _mockMarkers = [
    MarkerModel(
      id: 'thorong_la',
      trailId: 'annapurna_circuit',
      title: 'Thorong La High Pass',
      description: 'Highest pass point at 5,416 meters above sea level.',
      latitude: 28.7941,
      longitude: 83.9353,
      type: 'peak',
    ),
    MarkerModel(
      id: 'muktinath_temple',
      trailId: 'annapurna_circuit',
      title: 'Muktinath Sacred Temple',
      description: 'Sacred pilgrimage site for Hindus and Buddhists.',
      latitude: 28.8169,
      longitude: 83.8722,
      type: 'viewpoint',
    ),
    MarkerModel(
      id: 'ebc_viewpoint',
      trailId: 'everest_base_camp',
      title: 'Kala Patthar Viewpoint',
      description: 'Best panoramic view of Mount Everest summit.',
      latitude: 27.9958,
      longitude: 86.8284,
      type: 'viewpoint',
    ),
  ];
}
