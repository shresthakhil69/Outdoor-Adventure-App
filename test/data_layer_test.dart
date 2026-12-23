import 'package:flutter_test/flutter_test.dart';
import 'package:outdoor_adventure/constants/sample_trails.dart';
import 'package:outdoor_adventure/model/invite_model.dart';
import 'package:outdoor_adventure/model/trail_model.dart';
import 'package:outdoor_adventure/model/trip_model.dart';
import 'package:outdoor_adventure/model/weather_model.dart';
import 'package:outdoor_adventure/repo/invite_repo.dart';
import 'package:outdoor_adventure/repo/packing_repo.dart';
import 'package:outdoor_adventure/model/marker_model.dart';
import 'package:outdoor_adventure/repo/trail_repo.dart';
import 'package:outdoor_adventure/repo/trip_repo.dart';
import 'package:outdoor_adventure/repo/trip_repo_impl.dart';
import 'package:outdoor_adventure/repo/weather_repo.dart';
import 'package:outdoor_adventure/services/weather_service.dart';
import 'package:outdoor_adventure/utils/trail_search.dart';
import 'package:outdoor_adventure/utils/weather_rules.dart';
import 'package:outdoor_adventure/viewmodel/trail_view_model.dart';
import 'package:outdoor_adventure/viewmodel/trip_view_model.dart';

// ---- fakes -----------------------------------------------------------------

class _TripRepo implements TripRepo {
  final List<TripModel> trips = [];
  @override
  Future<String> createTrip(TripModel trip) async {
    trips.add(trip.copyWith(id: 'trip${trips.length + 1}'));
    return 'trip${trips.length}';
  }

  @override
  Future<List<TripModel>> getUpcomingTrips(String userId) async => [...trips];
  @override
  Future<TripModel?> getTripById(String id, String userId) async =>
      trips.where((t) => t.id == id).firstOrNull;
  @override
  Future<void> updateItinerary(String a, String b, String c) async {}
  @override
  Future<void> updateTrip(String id, String userId,
      {String? tripName, DateTime? startDate, DateTime? endDate, String? itineraryNotes}) async {
    final i = trips.indexWhere((t) => t.id == id);
    trips[i] = trips[i].copyWith(
        tripName: tripName, startDate: startDate, endDate: endDate, itineraryNotes: itineraryNotes);
  }

  @override
  Future<void> startTrip(String id, String userId) async {
    final i = trips.indexWhere((t) => t.id == id);
    trips[i] = trips[i].copyWith(status: TripStatus.active);
  }

  @override
  Future<void> deleteTrip(String id, String userId) async =>
      trips.removeWhere((t) => t.id == id);
}

class _TrailRepo implements TrailRepo {
  @override
  Future<List<TrailModel>> getAllTrails() async => [];
  @override
  Future<List<TrailModel>> getTrails() async => [];
  @override
  Future<TrailModel?> getTrailById(String id) async => null;
  @override
  Future<List<MarkerModel>> getPointsOfInterest(String trailId) async => [];
  @override
  Future<void> seedTrails(List<TrailModel> trails) async {}
  @override
  Future<List<TrailModel>> getFeaturedTrails({int limit = 6}) async => [];
}

class _InviteRepo implements InviteRepo {
  final List<InviteModel> sent = [];
  final List<InviteModel> removed = [];
  final List<String> answers = [];
  @override
  Future<void> sendInvite(InviteModel invite) async => sent.add(invite);
  @override
  Future<List<InviteModel>> getInvitesForTrip(String o, String t) async =>
      sent.where((i) => i.tripId == t).map((i) => i.copyWith(status: InviteStatus.accepted)).toList();
  @override
  Future<List<InviteModel>> getPendingInvitesForUser(String uid) async => [];
  @override
  Future<void> respond(InviteModel invite, {required bool accept}) async =>
      answers.add('${invite.docId}:$accept');
  @override
  Future<void> removeInvite(InviteModel invite) async => removed.add(invite);
}

class _PackingRepo implements PackingRepo {
  List<PackingItem>? saved;
  String? savedListId;
  List<PackingItem> existing = [];
  @override
  Future<List<PackingItem>> loadOrCreate(String u, String l, {required String templateId}) async => existing;
  @override
  Future<void> save(String u, String l, List<PackingItem> items, {required String templateId}) async {
    saved = items;
    savedListId = l;
  }
}

class _Source implements WeatherSource {
  int calls = 0;
  bool fail = false;
  DateTime? lastFrom, lastTo;
  double? lastElevation;
  List<DayForecast> days;
  _Source(this.days);
  @override
  Future<List<DayForecast>> fetchDaily({required double lat, required double lng,
      required DateTime from, required DateTime to, double? elevationM}) async {
    calls++;
    lastFrom = from;
    lastTo = to;
    lastElevation = elevationM;
    if (fail) throw const WeatherUnavailable('offline');
    return days;
  }
}

DayForecast _day(DateTime d, {double min = 12, double rain = 0, int code = 1, double wind = 10}) =>
    DayForecast(
      date: d, tempMinC: min, tempMaxC: min + 8, precipitationMm: rain,
      precipitationChance: 0, windMaxKmh: wind, weatherCode: code,
      summary: WeatherRules.describe(code),
    );

TrailModel _t(String id, {double rating = 4, int reviews = 10, bool featured = false}) =>
    TrailModel(
      id: id, name: id, subtitle: '', region: 'Nepal', activity: 'Hiking',
      difficulty: 'Easy', distanceKm: 5, durationHours: 2, elevationGainM: 100,
      maxElevationM: 1500, lat: 28, lng: 84, rating: rating, reviewCount: reviews,
      featured: featured,
    );

void main() {
  // ---------------------------------------------------------------- US16
  group('US16 search', () {
    List<String> names(String q) =>
        TrailSearch.rank(sampleTrails, q).map((t) => t.id).toList();

    test('Annapurna returns the Annapurna trails', () {
      final r = names('Annapurna');
      expect(r.contains('abc'), true);
      expect(r.contains('poon-hill'), true);
    });
    test('Everest Base Camp finds the trek', () {
      expect(names('Everest Base Camp').first, 'ebc');
    });
    test('alias EBC works', () => expect(names('ebc').first, 'ebc'));
    test('small spelling mistakes still match', () {
      expect(names('Annapurnna').contains('abc'), true);
      expect(names('Everst base camp').first, 'ebc');
      expect(names('langtng').contains('langtang'), true);
    });
    test('nothing matches nonsense', () => expect(names('zzzzqqq'), isEmpty));
    test('every typed word must match', () {
      expect(names('Everest Phewa'), isEmpty);
    });
    test('permit info is on each result', () {
      final ebc = sampleTrails.firstWhere((t) => t.id == 'ebc');
      final sarangkot = sampleTrails.firstWhere((t) => t.id == 'sarangkot');
      expect(ebc.permitRequired, true);
      expect(ebc.permitLabel, 'Permit required');
      expect(sarangkot.permitLabel, 'No permit needed');
    });
    test('distance function', () {
      expect(TrailSearch.distance('kitten', 'sitting'), 3);
      expect(TrailSearch.distance('abcd', 'abdc'), 1); // swap
    });
  });

  // ---------------------------------------------------------------- model
  group('TrailModel new fields', () {
    test('toMap/fromMap round trip', () {
      for (final t in sampleTrails) {
        final back = TrailModel.fromMap(t.id, t.toMap());
        expect(back.permits.length, t.permits.length);
        expect(back.permitRequired, t.permitRequired);
        expect(back.featured, t.featured);
        expect(back.bestSeason, t.bestSeason);
        expect(back.aliases.length, t.aliases.length);
      }
    });
    test('old documents without the new fields still load', () {
      final t = TrailModel.fromMap('x', {
        'name': 'Old', 'activity': 'Hiking', 'difficulty': 'Easy',
        'distanceKm': 1, 'durationHours': 1, 'elevationGainM': 1,
        'maxElevationM': 1, 'lat': 1, 'lng': 1,
      });
      expect(t.permitRequired, false);
      expect(t.featured, false);
      expect(t.difficultyPlain.startsWith('Easy'), true);
    });
    test('searchKeywords are lower-case words', () {
      final ebc = sampleTrails.firstWhere((t) => t.id == 'ebc');
      expect(ebc.searchKeywords.contains('everest'), true);
      expect(ebc.searchKeywords.contains('ebc'), true);
    });
    test('seed data is complete', () {
      for (final t in sampleTrails) {
        expect(t.bestSeason, isNotEmpty, reason: t.id);
        expect(t.difficultyNote, isNotEmpty, reason: t.id);
        // the home screen filters hide trails above these limits by default
        expect(t.elevationGainM <= TrailViewModel.maxGainLimit, true, reason: t.id);
        expect(t.distanceKm <= TrailViewModel.maxDistanceLimit, true, reason: t.id);
      }
    });
  });

  // ---------------------------------------------------------- US17 / US19
  group('US17 featured and US19 sort', () {
    TrailViewModel vmWith(List<TrailModel> trails) {
      final vm = TrailViewModel(repo: _TrailRepo());
      vm.debugSetTrails(trails);
      return vm;
    }

    test('featured trails first by rating, falls back to top rated', () {
      final vm = vmWith([_t('a', rating: 4.1), _t('b', rating: 4.9, featured: true), _t('c', rating: 4.5, featured: true)]);
      expect(vm.featuredTrails.map((t) => t.id).toList(), ['b', 'c']);
      final none = vmWith([_t('a', rating: 4.1), _t('b', rating: 4.9)]);
      expect(none.featuredTrails.first.id, 'b');
    });
    test('sort by rating and popularity, kept while filtering', () {
      final vm = vmWith([
        _t('a', rating: 4.2, reviews: 900),
        _t('b', rating: 4.9, reviews: 100),
        _t('c', rating: 4.5, reviews: 500),
      ]);
      vm.setSort(TrailSort.highestRated);
      expect(vm.visibleTrails.map((t) => t.id).toList(), ['b', 'c', 'a']);
      vm.setSort(TrailSort.mostPopular);
      expect(vm.visibleTrails.map((t) => t.id).toList(), ['a', 'c', 'b']);
      vm.applyFilters(difficulty: 'Easy', maxDistanceKm: 200, maxGainM: 4000, maxHours: 200);
      expect(vm.sort, TrailSort.mostPopular);
      vm.resetFilters();
      expect(vm.sort, TrailSort.mostPopular);
    });
    test('typo search through the view model', () {
      final vm = vmWith(sampleTrails);
      vm.setQuery('everst');
      expect(vm.visibleTrails.map((t) => t.id).toList(), ['ebc']);
    });
  });

  // ---------------------------------------------------------------- US37
  group('US37 weather', () {
    final now = DateTime(2026, 12, 12, 9);

    test('parse reads the Open-Meteo response', () {
      final days = WeatherService.parse({
        'daily': {
          'time': ['2026-12-13', '2026-12-14'],
          'weather_code': [63, 0],
          'temperature_2m_max': [14.2, 18.0],
          'temperature_2m_min': [3.5, null],
          'precipitation_sum': [22.4, 0.0],
          'precipitation_probability_max': [90, 5],
          'wind_speed_10m_max': [31.0, 12.5],
        }
      });
      expect(days.length, 2);
      expect(days[0].date, DateTime(2026, 12, 13));
      expect(days[0].summary, 'Rain');
      expect(days[0].precipitationChance, 90);
      expect(days[1].tempMinC, 0); // null becomes 0
    });
    test('bad response is an error, not a crash', () {
      var threw = false;
      try {
        WeatherService.parse({'error': true});
      } on FormatException {
        threw = true;
      }
      expect(threw, true);
    });
    test('url has dates, timezone and elevation', () {
      final uri = WeatherService().buildUri(
          lat: 28.4, lng: 83.6833, from: DateTime(2026, 12, 13), to: DateTime(2026, 12, 15), elevationM: 3210);
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.queryParameters['start_date'], '2026-12-13');
      expect(uri.queryParameters['end_date'], '2026-12-15');
      expect(uri.queryParameters['elevation'], '3210');
      expect(uri.queryParameters['timezone'], 'auto');
      expect(uri.queryParameters['daily']!.contains('weather_code'), true);
    });
    test('window: clamps to today..today+15', () {
      final w = WeatherService.clampToWindow(DateTime(2026, 12, 10), DateTime(2026, 12, 14), now)!;
      expect(w.from, DateTime(2026, 12, 12));
      expect(w.to, DateTime(2026, 12, 14));
      final far = WeatherService.clampToWindow(DateTime(2026, 12, 20), DateTime(2027, 1, 20), now)!;
      expect(far.to, DateTime(2026, 12, 27));
      expect(WeatherService.clampToWindow(DateTime(2027, 2, 1), DateTime(2027, 2, 3), now), isNull);
      expect(WeatherService.clampToWindow(DateTime(2026, 12, 1), DateTime(2026, 12, 3), now), isNull);
    });
    test('warnings: heavy rain, cold, freezing, snow, thunder, wind', () {
      final w = WeatherRules.warningsFor([
        _day(DateTime(2026, 12, 13), rain: 25),
        _day(DateTime(2026, 12, 14), min: 4),
        _day(DateTime(2026, 12, 15), min: -3, code: 73),
        _day(DateTime(2026, 12, 16), code: 95, wind: 60),
        _day(DateTime(2026, 12, 17)), // fine
      ]);
      final types = w.map((x) => x.type).toList();
      expect(types.contains(WeatherWarningType.heavyRain), true);
      expect(types.contains(WeatherWarningType.lowTemperature), true);
      expect(types.contains(WeatherWarningType.freezing), true);
      expect(types.contains(WeatherWarningType.snow), true);
      expect(types.contains(WeatherWarningType.thunderstorm), true);
      expect(types.contains(WeatherWarningType.strongWind), true);
      expect(w.any((x) => x.date == DateTime(2026, 12, 17)), false);
      expect(w.firstWhere((x) => x.type == WeatherWarningType.lowTemperature).severity, WarningSeverity.advisory);
    });
    test('repo caches, refreshes, falls back to stale, explains out-of-range', () async {
      var clock = now;
      final src = _Source([_day(DateTime(2026, 12, 13), rain: 30), _day(DateTime(2026, 12, 14))]);
      final repo = WeatherRepoImpl(source: src, now: () => clock);
      final f1 = await repo.getForecast(tripId: 't', lat: 1, lng: 1,
          start: DateTime(2026, 12, 13), end: DateTime(2026, 12, 14), elevationM: 2000);
      expect(f1.hasWarnings, true);
      expect(f1.coversAllDays, true);
      expect(src.lastElevation, 2000);
      await repo.getForecast(tripId: 't', lat: 1, lng: 1,
          start: DateTime(2026, 12, 13), end: DateTime(2026, 12, 14));
      expect(src.calls, 1); // cached

      // new dates = new request
      await repo.getForecast(tripId: 't', lat: 1, lng: 1,
          start: DateTime(2026, 12, 13), end: DateTime(2026, 12, 15));
      expect(src.calls, 2);

      // cache expires, network down: old forecast shown as stale
      clock = now.add(const Duration(hours: 2));
      src.fail = true;
      final stale = await repo.getForecast(tripId: 't', lat: 1, lng: 1,
          start: DateTime(2026, 12, 13), end: DateTime(2026, 12, 14));
      expect(stale.isStale, true);
      expect(stale.days.length, 2);

      // nothing cached and offline: an error the screen can show
      var threw = false;
      try {
        await repo.getForecast(tripId: 'other', lat: 1, lng: 1,
            start: DateTime(2026, 12, 20), end: DateTime(2026, 12, 21));
      } on WeatherUnavailable {
        threw = true;
      }
      expect(threw, true);

      // too far ahead: no request, a clear note
      final calls = src.calls;
      final far = await repo.getForecast(tripId: 'far', lat: 1, lng: 1,
          start: DateTime(2027, 3, 1), end: DateTime(2027, 3, 3));
      expect(far.days, isEmpty);
      expect(far.note!.contains('16 days'), true);
      expect(src.calls, calls);
    });
    test('view model: loads forecast, changing dates refreshes it', () async {
      final trips = _TripRepo();
      final src = _Source([_day(DateTime(2026, 12, 13), min: 1)]);
      final vm = TripViewModel(
        tripRepo: trips,
        weatherRepo: WeatherRepoImpl(source: src, now: () => DateTime(2026, 12, 12, 9)),
        currentUser: () => 'u',
      );
      final id = await vm.createTrip(
          userId: 'u', trailId: 'x', tripName: 'T',
          startDate: DateTime(2026, 12, 13), endDate: DateTime(2026, 12, 13), itineraryNotes: '');
      final trip = vm.upcomingTrips.single;
      final trail = _t('x');
      await vm.loadForecast(trip, trail);
      expect(vm.forecastFor(id)!.hasWarnings, true);
      expect(src.lastElevation, 1500);

      await vm.updateTripDates(
          tripId: id, userId: 'u',
          startDate: DateTime(2026, 12, 14), endDate: DateTime(2026, 12, 15), trail: trail);
      expect(src.lastFrom, DateTime(2026, 12, 14));
      expect(vm.upcomingTrips.single.startDate, DateTime(2026, 12, 14));

      var threw = false;
      try {
        await vm.updateTripDates(tripId: id, userId: 'u',
            startDate: DateTime(2026, 12, 16), endDate: DateTime(2026, 12, 15));
      } on ArgumentError {
        threw = true;
      }
      expect(threw, true);

      await vm.loadForecast(trip, null);
      expect(vm.forecastErrorFor(id), isNotNull);
    });
  });

  // ---------------------------------------------------------------- US39
  group('US39 trips', () {
    TripModel trip(String id, DateTime s, DateTime e, {bool done = false}) => TripModel(
        id: id, userId: 'u', trailId: 't', tripName: id, startDate: s, endDate: e,
        itineraryNotes: '', isCompleted: done);

    test('upcoming: sorted by date, hides finished and completed trips', () {
      final now = DateTime(2026, 12, 12, 15);
      final list = TripRepoImpl.filterUpcoming([
        trip('late', DateTime(2026, 12, 30), DateTime(2026, 12, 31)),
        trip('today', DateTime(2026, 12, 12, 6), DateTime(2026, 12, 12, 9)),
        trip('past', DateTime(2026, 12, 1), DateTime(2026, 12, 2)),
        trip('done', DateTime(2026, 12, 20), DateTime(2026, 12, 21), done: true),
        trip('soon', DateTime(2026, 12, 15), DateTime(2026, 12, 16)),
      ], now);
      expect(list.map((t) => t.id).toList(), ['today', 'soon', 'late']);
    });
    test('start trip marks it active', () async {
      final vm = TripViewModel(tripRepo: _TripRepo(), currentUser: () => 'u');
      final id = await vm.createTrip(userId: 'u', trailId: 't', tripName: 'T',
          startDate: DateTime(2030, 1, 1), endDate: DateTime(2030, 1, 2), itineraryNotes: '');
      final started = await vm.startTrip(tripId: id, userId: 'u');
      expect(started!.isActive, true);
    });
    test('rename', () async {
      final vm = TripViewModel(tripRepo: _TripRepo(), currentUser: () => 'u');
      final id = await vm.createTrip(userId: 'u', trailId: 't', tripName: 'T',
          startDate: DateTime(2030, 1, 1), endDate: DateTime(2030, 1, 2), itineraryNotes: '');
      await vm.renameTrip(tripId: id, userId: 'u', tripName: 'New');
      expect(vm.upcomingTrips.single.tripName, 'New');
    });
    test('model round trip keeps the new fields', () {
      final t = trip('a', DateTime(2030, 1, 1), DateTime(2030, 1, 2)).copyWith(
          type: TripType.weekendRide, distanceKm: 36, avgSpeedKmh: 18, status: TripStatus.active);
      final m = t.toMap();
      expect(m['type'], 'weekend_ride');
      expect(m['distanceKm'], 36);
      expect(t.estimatedMinutes, 24 * 60);
    });
  });

  // ---------------------------------------------------------------- US38
  group('US38 weekend ride is saved with structured fields', () {
    test('type, distance, speed and start time', () async {
      final repo = _TripRepo();
      final vm = TripViewModel(tripRepo: repo, currentUser: () => 'u');
      await vm.planWeekendRide(userId: 'u', routeId: 'r', routeName: 'Ridge',
          startTime: DateTime(2030, 1, 5, 7), routeDistanceKm: 36, avgSpeedKmh: 18);
      final t = repo.trips.single;
      expect(t.type, TripType.weekendRide);
      expect(t.distanceKm, 36);
      expect(t.avgSpeedKmh, 18);
      expect(t.startDate, DateTime(2030, 1, 5, 7));
      expect(t.estimatedMinutes, 120);
    });
  });

  // ---------------------------------------------------------------- US33
  group('US33 camping checklist is saved', () {
    test('toggle, add own item, remove: each change is saved', () async {
      final packing = _PackingRepo();
      final vm = TripViewModel(tripRepo: _TripRepo(), packingRepo: packing, currentUser: () => 'u');
      vm.toggleCampingItem('c1');
      await Future<void>.delayed(Duration.zero);
      expect(packing.saved!.firstWhere((i) => i.id == 'c1').isPacked, true);
      expect(packing.savedListId, 'camping');

      vm.addCampingItem('  Teddy bear ');
      await Future<void>.delayed(Duration.zero);
      expect(vm.totalCampingCount, 8);
      expect(packing.saved!.last.name, 'Teddy bear');
      expect(packing.saved!.last.isCustom, true);

      vm.addCampingItem('   '); // ignored
      expect(vm.totalCampingCount, 8);

      vm.removeCampingItem('c2');
      expect(vm.totalCampingCount, 7);
      expect(vm.packedCampingCount, 1);
    });
    test('guest does not save, loading brings back saved list', () async {
      final packing = _PackingRepo();
      final guest = TripViewModel(tripRepo: _TripRepo(), packingRepo: packing, currentUser: () => 'guest');
      guest.toggleCampingItem('c1');
      await Future<void>.delayed(Duration.zero);
      expect(packing.saved, isNull);

      packing.existing = [PackingItem(id: 'z', name: 'Saved', category: 'x', isPacked: true)];
      final vm = TripViewModel(tripRepo: _TripRepo(), packingRepo: packing, currentUser: () => 'u');
      await vm.loadCampingChecklist(listId: 'trip9');
      expect(vm.campingChecklist.single.name, 'Saved');
      expect(vm.packedCampingCount, 1);
    });
    test('PackingItem round trip', () {
      final i = PackingItem(id: 'a', name: 'n', category: 'c', isPacked: true, isCustom: true);
      final b = PackingItem.fromMap(i.toMap());
      expect(b.isPacked && b.isCustom, true);
    });
  });

  // ---------------------------------------------------------------- US35
  group('US35 invites are saved', () {
    test('invite on a real trip is saved with owner, trip name and dates', () async {
      final invites = _InviteRepo();
      final trips = _TripRepo();
      final vm = TripViewModel(tripRepo: trips, inviteRepo: invites, currentUser: () => 'owner');
      final id = await vm.createTrip(userId: 'owner', trailId: 't', tripName: 'Poon Hill',
          startDate: DateTime(2030, 1, 1), endDate: DateTime(2030, 1, 3), itineraryNotes: '');
      expect(vm.inviteFriend(id, '@Sita_G'), isNull);
      await Future<void>.delayed(Duration.zero);
      final sent = invites.sent.single;
      expect(sent.ownerId, 'owner');
      expect(sent.tripName, 'Poon Hill');
      expect(sent.startDate, DateTime(2030, 1, 1));
      expect(sent.docId, '${id}_sita_g');
      expect(sent.toMap()['status'], 'pending');
    });
    test('draft invites are saved only when the trip exists', () async {
      final invites = _InviteRepo();
      final vm = TripViewModel(tripRepo: _TripRepo(), inviteRepo: invites, currentUser: () => 'owner');
      vm.inviteFriend(TripViewModel.draftTripId, '9841234567');
      await Future<void>.delayed(Duration.zero);
      expect(invites.sent, isEmpty);

      final id = await vm.createTrip(userId: 'owner', trailId: 't', tripName: 'Ride',
          startDate: DateTime(2030, 1, 1), endDate: DateTime(2030, 1, 1), itineraryNotes: '');
      vm.moveInvites(TripViewModel.draftTripId, id);
      await Future<void>.delayed(Duration.zero);
      expect(invites.sent.single.tripId, id);
      expect(invites.sent.single.id, '+9779841234567');
      expect(invites.sent.single.tripName, 'Ride');
    });
    test('organizer sees answers after loadInvites, remove deletes', () async {
      final invites = _InviteRepo();
      final vm = TripViewModel(tripRepo: _TripRepo(), inviteRepo: invites, currentUser: () => 'owner');
      final id = await vm.createTrip(userId: 'owner', trailId: 't', tripName: 'T',
          startDate: DateTime(2030, 1, 1), endDate: DateTime(2030, 1, 2), itineraryNotes: '');
      vm.inviteFriend(id, 'sita_g');
      await Future<void>.delayed(Duration.zero);
      expect(vm.acceptedCount(id), 0);
      await vm.loadInvites(id);
      expect(vm.acceptedCount(id), 1);
      vm.removeInvite(id, 'sita_g');
      await Future<void>.delayed(Duration.zero);
      expect(invites.removed.single.id, 'sita_g');
    });
    test('invited person answers', () async {
      final invites = _InviteRepo();
      final vm = TripViewModel(tripRepo: _TripRepo(), inviteRepo: invites, currentUser: () => 'me');
      final inv = InviteModel(id: 'me_key', contact: '@me', method: InviteMethod.username,
          invitedAt: DateTime(2030), tripId: 'T1', ownerId: 'o', inviteeUid: 'me');
      await vm.respondToMyInvite(inv, accept: true);
      expect(invites.answers.single, 'T1_me_key:true');
    });
    test('invite round trip through toMap/fromMap fields', () {
      final inv = InviteModel(id: 'k', contact: '@k', method: InviteMethod.phone,
          invitedAt: DateTime(2030), tripId: 'T', ownerId: 'o', status: InviteStatus.declined);
      final m = inv.toMap();
      expect(m['method'], 'phone');
      expect(m['status'], 'declined');
      expect(m['contactKey'], 'k');
    });
  });
}
