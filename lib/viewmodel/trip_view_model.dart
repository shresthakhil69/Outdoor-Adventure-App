import 'package:flutter/material.dart';
import '../model/trip_model.dart';
import '../repo/trip_repo.dart';
import '../repo/trip_repo_implement.dart';

class PackingItem {
  final String id;
  final String name;
  final String category;
  bool isPacked;

  PackingItem({
    required this.id,
    required this.name,
    required this.category,
    this.isPacked = false,
  });
}

class TripViewModel extends ChangeNotifier {
  final TripRepo _tripRepo;

  List<TripModel> _upcomingTrips = [];
  bool _isLoading = false;

  // Packing checklists for US33 and US34
  List<PackingItem> _campingChecklist = [];
  List<PackingItem> _dayHikeChecklist = [];
  final Map<String, List<String>> _invitedParticipants = {};

  TripViewModel({TripRepo? tripRepo})
      : _tripRepo = tripRepo ?? TripRepoImplement() {
    _initChecklists();
  }

  List<TripModel> get upcomingTrips => _upcomingTrips;
  bool get isLoading => _isLoading;
  List<PackingItem> get campingChecklist => _campingChecklist;
  List<PackingItem> get dayHikeChecklist => _dayHikeChecklist;

  void _initChecklists() {
    _campingChecklist = [
      PackingItem(id: 'c1', name: 'Family Tent & Stakes', category: 'Shelter'),
      PackingItem(id: 'c2', name: 'Sleeping Bags for Children', category: 'Bedding'),
      PackingItem(id: 'c3', name: 'Extra Kids Clothes & Jackets', category: 'Clothing'),
      PackingItem(id: 'c4', name: 'Comprehensive First-Aid Kit', category: 'Safety'),
      PackingItem(id: 'c5', name: 'Portable Stove & Fuel', category: 'Cooking'),
      PackingItem(id: 'c6', name: 'Water Filter & Bottles', category: 'Hydration'),
      PackingItem(id: 'c7', name: 'Kids Headlamps & Batteries', category: 'Lighting'),
    ];

    _dayHikeChecklist = [
      PackingItem(id: 'dh1', name: 'Water (2L Minimum)', category: 'Hydration'),
      PackingItem(id: 'dh2', name: 'Sturdy Hiking Boots/Shoes', category: 'Footwear'),
      PackingItem(id: 'dh3', name: 'Rain Jacket / Poncho', category: 'Weather Protection'),
      PackingItem(id: 'dh4', name: 'High-Energy Trail Snacks', category: 'Nutrition'),
      PackingItem(id: 'dh5', name: 'Sunscreen & Sunglasses', category: 'Protection'),
    ];
  }

  /// US31: Create a new multi-day trip with dates & up to 10 participants
  Future<String> createTrip({
    required String userId,
    required String trailId,
    required String tripName,
    required DateTime startDate,
    required DateTime endDate,
    required String itineraryNotes,
    List<String>? participants,
  }) async {
    _isLoading = true;
    notifyListeners();

    // Acceptance Criteria: Return date cannot be before start date
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('Return date cannot be before start date.');
    }

    // Acceptance Criteria: Maximum 10 participants
    if (participants != null && participants.length > 10) {
      throw ArgumentError('You can add up to 10 participants.');
    }

    final newTrip = TripModel(
      id: '',
      userId: userId,
      trailId: trailId,
      tripName: tripName,
      startDate: startDate,
      endDate: endDate,
      itineraryNotes: itineraryNotes,
    );

    final tripId = await _tripRepo.createTrip(newTrip);
    if (participants != null && participants.isNotEmpty) {
      _invitedParticipants[tripId] = participants;
    }

    await listUpcomingTrips(userId);

    _isLoading = false;
    notifyListeners();
    return tripId;
  }

  /// US32: List upcoming trips for a user
  Future<void> listUpcomingTrips(String userId) async {
    _isLoading = true;
    notifyListeners();

    _upcomingTrips = await _tripRepo.getUpcomingTrips(userId);

    _isLoading = false;
    notifyListeners();
  }

  /// US39: Update itinerary notes for a trip
  Future<void> updateItinerary({
    required String tripId,
    required String userId,
    required String itineraryNotes,
  }) async {
    _isLoading = true;
    notifyListeners();

    await _tripRepo.updateItinerary(tripId, userId, itineraryNotes);
    await listUpcomingTrips(userId);

    _isLoading = false;
    notifyListeners();
  }

  /// US33: Toggle family camping checklist item
  void toggleCampingItem(String id) {
    final item = _campingChecklist.firstWhere((element) => element.id == id);
    item.isPacked = !item.isPacked;
    notifyListeners();
  }

  int get packedCampingCount =>
      _campingChecklist.where((i) => i.isPacked).length;

  /// US34: Toggle day hike checklist item & adapt list based on difficulty
  void toggleDayHikeItem(String id) {
    final item = _dayHikeChecklist.firstWhere((element) => element.id == id);
    item.isPacked = !item.isPacked;
    notifyListeners();
  }

  void adaptDayHikeListForDifficulty(String difficulty) {
    if (difficulty == 'Hard' || difficulty == 'Expert') {
      if (!_dayHikeChecklist.any((i) => i.id == 'dh6')) {
        _dayHikeChecklist.add(PackingItem(
            id: 'dh6', name: 'Emergency Blanket & Thermal Layer', category: 'Safety'));
        _dayHikeChecklist.add(PackingItem(
            id: 'dh7', name: 'Trekking Poles & Crampons', category: 'Gear'));
      }
    }
    notifyListeners();
  }

  /// US35: Invite up to 10 friends to a trip
  void inviteParticipants(String tripId, List<String> invites) {
    final current = _invitedParticipants[tripId] ?? [];
    final updated = {...current, ...invites}.toList();
    if (updated.length > 10) {
      throw ArgumentError('You can invite up to 10 participants max.');
    }
    _invitedParticipants[tripId] = updated;
    notifyListeners();
  }

  List<String> getInvitedParticipants(String tripId) =>
      _invitedParticipants[tripId] ?? [];

  /// US38: Plan a weekend ride with start time & estimated ride time
  Future<String> planWeekendRide({
    required String userId,
    required String routeId,
    required String routeName,
    required DateTime startTime,
    required double routeDistanceKm,
    double avgSpeedKmh = 18.0,
  }) async {
    final hours = routeDistanceKm / avgSpeedKmh;
    final estimatedEndTime = startTime.add(Duration(minutes: (hours * 60).round()));

    final notes = 'Weekend Cycling Ride • Distance: ${routeDistanceKm}km • '
        'Avg Speed: ${avgSpeedKmh}km/h • Est. Duration: ${hours.toStringAsFixed(1)} hrs';

    return await createTrip(
      userId: userId,
      trailId: routeId,
      tripName: 'Cycling: $routeName',
      startDate: startTime,
      endDate: estimatedEndTime,
      itineraryNotes: notes,
    );
  }
}
