import '../model/trip_model.dart';

abstract class TripRepo {
  Future<String> createTrip(TripModel trip);
  Future<List<TripModel>> getUpcomingTrips(String userId);
  Future<void> updateItinerary(String tripId, String userId, String itineraryNotes);
  Future<void> deleteTrip(String tripId, String userId);
}
