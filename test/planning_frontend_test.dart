import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/model/favorite_model.dart';
import 'package:outdoor_adventure/model/invite_model.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/model/trip_model.dart';
import 'package:outdoor_adventure/repo/favorite_repo.dart';
import 'package:outdoor_adventure/repo/trip_repo.dart';
import 'package:outdoor_adventure/utils/invite_validator.dart';
import 'package:outdoor_adventure/utils/ride_estimate.dart';
import 'package:outdoor_adventure/viewmodel/favorite_view_model.dart';
import 'package:outdoor_adventure/viewmodel/trip_view_model.dart';

class _FakeTripRepo implements TripRepo {
  final List<TripModel> trips = [];

  @override
  Future<String> createTrip(TripModel trip) async {
    trips.add(trip.copyWith(id: 'trip1'));
    return 'trip1';
  }

  @override
  Future<List<TripModel>> getUpcomingTrips(String userId) async => trips;

  @override
  Future<void> updateItinerary(
      String tripId, String userId, String itineraryNotes) async {}

  @override
  Future<void> deleteTrip(String tripId, String userId) async =>
      trips.removeWhere((t) => t.id == tripId);
}

class _FakeFavoriteRepo implements FavoriteRepo {
  final Set<String> ids = {};

  @override
  Future<void> addFavorite(String userId, String trailId) async =>
      ids.add(trailId);

  @override
  Future<void> removeFavorite(String userId, String trailId) async =>
      ids.remove(trailId);

  @override
  Future<bool> isFavorite(String userId, String trailId) async =>
      ids.contains(trailId);

  @override
  Future<List<FavoriteModel>> getFavorites(String userId) async => [
        for (final id in ids)
          FavoriteModel(
              id: id, userId: userId, trailId: id, addedAt: DateTime.now()),
      ];
}

TrailModel _trail(String id, String activity) => TrailModel(
      id: id,
      name: id,
      subtitle: '',
      region: 'Nepal',
      activity: activity,
      difficulty: 'Easy',
      distanceKm: 10,
      durationHours: 2,
      elevationGainM: 100,
      maxElevationM: 1000,
      lat: 0,
      lng: 0,
    );

void main() {
  group('US38 ride estimate', () {
    test('36 km at 18 km/h is 2 hours', () {
      expect(estimateRideDuration(36, 18), const Duration(hours: 2));
    });
    test('formatting', () {
      expect(formatDuration(const Duration(minutes: 150)), '2h 30m');
      expect(formatDuration(const Duration(minutes: 45)), '45m');
      expect(formatDuration(const Duration(hours: 2)), '2h');
    });
    test('bad input gives zero', () {
      expect(estimateRideDuration(0, 18), Duration.zero);
      expect(estimateRideDuration(20, 0), Duration.zero);
    });
    test('planWeekendRide saves a trip that ends at start + ride time', () async {
      final repo = _FakeTripRepo();
      final vm = TripViewModel(tripRepo: repo);
      final start = DateTime(2030, 1, 5, 7, 0);
      final id = await vm.planWeekendRide(
        userId: 'u',
        routeId: 'r',
        routeName: 'Route',
        startTime: start,
        routeDistanceKm: 36,
        avgSpeedKmh: 18,
      );
      expect(id, 'trip1');
      expect(vm.upcomingTrips.single.endDate, DateTime(2030, 1, 5, 9, 0));
      expect(vm.isLoading, false);

      // US39: deleting removes it from My trips
      await vm.deleteTrip(tripId: 'trip1', userId: 'u');
      expect(vm.upcomingTrips, isEmpty);
    });
  });

  group('US35 invites', () {
    test('validator accepts usernames and phones', () {
      for (final ok in ['sita_g', '@sita_g', '9841234567', '+9779841234567', '+14155552671']) {
        expect(InviteValidator.validate(ok), isNull, reason: ok);
      }
    });
    test('validator rejects bad input', () {
      for (final bad in ['', 'ab', 'bad name', '12345', '+977123']) {
        expect(InviteValidator.validate(bad), isNotNull, reason: bad);
      }
    });
    test('duplicates, limit and statuses', () {
      final vm = TripViewModel(tripRepo: _FakeTripRepo());
      expect(vm.inviteFriend('t', 'sita_g'), isNull);
      expect(vm.inviteFriend('t', '@Sita_G'), isNotNull); // same person
      vm.respondToInvite('t', 'sita_g', accept: true);
      expect(vm.acceptedCount('t'), 1);

      for (var i = 0; i < 9; i++) {
        expect(vm.inviteFriend('t', 'friend_$i'), isNull);
      }
      expect(vm.activeInviteCount('t'), 10);
      expect(vm.inviteFriend('t', 'one_more'), isNotNull);

      // a declined person frees a place
      vm.respondToInvite('t', 'friend_0', accept: false);
      expect(vm.inviteFriend('t', 'one_more'), isNull);
      expect(vm.invitesFor('t').first.method, InviteMethod.username);
    });
    test('draft invites move to the new trip', () {
      final vm = TripViewModel(tripRepo: _FakeTripRepo());
      vm.inviteFriend(TripViewModel.draftTripId, '9841234567');
      vm.moveInvites(TripViewModel.draftTripId, 'trip1');
      expect(vm.invitesFor(TripViewModel.draftTripId), isEmpty);
      expect(vm.invitesFor('trip1').single.id, '+9779841234567');
    });
  });

  group('US34 day-hike list', () {
    test('list grows with difficulty and keeps ticks', () {
      final vm = TripViewModel(tripRepo: _FakeTripRepo());
      final easy = vm.dayHikeChecklist.length;
      vm.toggleDayHikeItem('dh3'); // rain jacket
      vm.setDayHikeDifficulty('Hard');
      expect(vm.dayHikeChecklist.length, greaterThan(easy));
      expect(vm.dayHikeChecklist.firstWhere((i) => i.id == 'dh3').isPacked, true);
      vm.setDayHikeDifficulty('Easy');
      expect(vm.dayHikeChecklist.length, easy);
      expect(vm.packedDayHikeCount, 1);
    });
  });

  group('US20 saved grouping', () {
    test('groups in fixed order and skips empty groups', () async {
      final vm = FavoriteViewModel(favoriteRepo: _FakeFavoriteRepo());
      final trails = [
        _trail('a', 'Trekking'),
        _trail('b', 'Camping'),
        _trail('c', 'Cycling'),
        _trail('d', 'Trekking'),
      ];
      await vm.addFavorite('u', 'a');
      await vm.addFavorite('u', 'b');
      await vm.addFavorite('u', 'd');
      final groups = vm.groupedByActivity(trails);
      expect(groups.keys.toList(), ['Camping', 'Trekking']);
      expect(groups['Trekking']!.length, 2);

      await vm.removeFavorite('u', 'b');
      expect(vm.groupedByActivity(trails).keys.toList(), ['Trekking']);
    });
  });
}
