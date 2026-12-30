import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/trip_model.dart';
import 'trip_repo.dart';

class TripRepoImplement implements TripRepo {
  final FirebaseFirestore _firestore;

  TripRepoImplement({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final List<TripModel> _localTrips = [];

  @override
  Future<String> createTrip(TripModel trip) async {
    String tripId = trip.id;
    try {
      final docRef = _firestore
          .collection('users')
          .doc(trip.userId)
          .collection('trips')
          .doc(trip.id.isNotEmpty ? trip.id : null);

      tripId = docRef.id;
      final finalTrip = trip.copyWith(id: tripId);
      await docRef.set(finalTrip.toMap());
    } catch (_) {
      if (tripId.isEmpty) {
        tripId = 'trip_${DateTime.now().millisecondsSinceEpoch}';
      }
    }

    final finalTrip = trip.copyWith(id: tripId);
    _localTrips.removeWhere((t) => t.id == tripId);
    _localTrips.add(finalTrip);
    return tripId;
  }

  @override
  Future<List<TripModel>> getUpcomingTrips(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('trips')
          .where('isCompleted', isEqualTo: false)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs
            .map((doc) => TripModel.fromFirestore(doc))
            .toList();
      }
    } catch (_) {}

    return _localTrips
        .where((t) => t.userId == userId && !t.isCompleted)
        .toList();
  }

  @override
  Future<void> deleteTrip(String tripId, String userId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('trips')
          .doc(tripId)
          .delete();
    } catch (_) {}

    _localTrips.removeWhere((t) => t.id == tripId);
  }

  @override
  Future<void> updateItinerary(
      String tripId, String userId, String itineraryNotes) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('trips')
          .doc(tripId)
          .update({'itineraryNotes': itineraryNotes});
    } catch (_) {}

    final index = _localTrips.indexWhere((t) => t.id == tripId);
    if (index != -1) {
      _localTrips[index] =
          _localTrips[index].copyWith(itineraryNotes: itineraryNotes);
    }
  }
}
