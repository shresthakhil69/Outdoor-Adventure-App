import 'package:flutter/material.dart';

import '../model/invite_model.dart';
import '../model/trip_model.dart';
import '../repo/trip_repo.dart';
<<<<<<< HEAD
import '../repo/trip_repo_impl.dart';
import '../utils/invite_validator.dart';
import '../utils/ride_estimate.dart';
=======
import '../repo/trip_repo_implement.dart';
>>>>>>> ff3c5bf075261693d15c264739a095939333978f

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
  /// US31 / US35: a trip can have at most 10 participants.
  static const int maxParticipants = 10;

  /// Invites made before the trip exists are kept under this id,
  /// then moved to the real trip id with [moveInvites].
  static const String draftTripId = 'draft';

  final TripRepo _tripRepo;

  List<TripModel> _upcomingTrips = [];
  bool _isLoading = false;

  // Packing checklists for US33 and US34
  List<PackingItem> _campingChecklist = [];
  List<PackingItem> _dayHikeChecklist = [];
  String _dayHikeDifficulty = 'Easy';

  // US35: invitations per trip id
  final Map<String, List<InviteModel>> _invites = {};

  TripViewModel({TripRepo? tripRepo})
      : _tripRepo = tripRepo ?? TripRepoImplement() {
    _initChecklists();
  }

  List<TripModel> get upcomingTrips => _upcomingTrips;
  bool get isLoading => _isLoading;
  List<PackingItem> get campingChecklist => _campingChecklist;
  List<PackingItem> get dayHikeChecklist => _dayHikeChecklist;
  String get dayHikeDifficulty => _dayHikeDifficulty;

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

    _dayHikeChecklist = _buildDayHikeList('Easy');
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
    // Acceptance Criteria: Return date cannot be before start date
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('Return date cannot be before start date.');
    }

    // Acceptance Criteria: Maximum 10 participants
    if (participants != null && participants.length > maxParticipants) {
      throw ArgumentError('You can add up to $maxParticipants participants.');
    }

    _isLoading = true;
    notifyListeners();

    try {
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
        final list = _invites.putIfAbsent(tripId, () => []);
        for (final p in participants) {
          list.add(InviteModel(
            id: InviteValidator.normalize(p),
            contact: p.trim(),
            method: InviteValidator.methodOf(p),
            invitedAt: DateTime.now(),
          ));
        }
      }

      await listUpcomingTrips(userId);
      return tripId;
    } finally {
      // Always switch loading off, even when something above throws.
      _isLoading = false;
      notifyListeners();
    }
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

  /// US39: delete a trip (the screen asks for confirmation first)
  Future<void> deleteTrip({
    required String tripId,
    required String userId,
  }) async {
    await _tripRepo.deleteTrip(tripId, userId);
    _invites.remove(tripId);
    await listUpcomingTrips(userId);
  }

  // ---------------------------------------------------------------------
  // US33: family camping checklist
  // ---------------------------------------------------------------------
  void toggleCampingItem(String id) {
    final item = _campingChecklist.firstWhere((element) => element.id == id);
    item.isPacked = !item.isPacked;
    notifyListeners();
  }

  int get packedCampingCount =>
      _campingChecklist.where((i) => i.isPacked).length;

  // ---------------------------------------------------------------------
  // US34: day-hike packing list. The list changes with trail difficulty.
  // ---------------------------------------------------------------------
  String _normalizeDifficulty(String d) {
    switch (d.trim().toLowerCase()) {
      case 'hard':
      case 'expert':
        return 'Hard';
      case 'moderate':
      case 'medium':
      case 'intermediate':
        return 'Moderate';
      default:
        return 'Easy';
    }
  }

  List<PackingItem> _buildDayHikeList(String difficulty) {
    final level = _normalizeDifficulty(difficulty);
    final isEasy = level == 'Easy';
    final isHard = level == 'Hard';

    return [
      PackingItem(
        id: 'dh1',
        name: isEasy
            ? 'Water (1 L)'
            : isHard
                ? 'Water (3 L)'
                : 'Water (2 L)',
        category: 'Hydration',
      ),
      PackingItem(
        id: 'dh2',
        name: isEasy ? 'Comfortable Walking Shoes' : 'Sturdy Hiking Boots',
        category: 'Footwear',
      ),
      PackingItem(id: 'dh3', name: 'Rain Jacket / Poncho', category: 'Weather Protection'),
      PackingItem(id: 'dh4', name: 'High-Energy Trail Snacks', category: 'Nutrition'),
      PackingItem(id: 'dh5', name: 'Sunscreen & Sunglasses', category: 'Protection'),
      if (!isEasy) ...[
        PackingItem(id: 'dh8', name: 'Warm Layer (fleece)', category: 'Clothing'),
        PackingItem(id: 'dh10', name: 'Offline Map & Power Bank', category: 'Navigation'),
      ],
      if (isHard) ...[
        PackingItem(id: 'dh9', name: 'Headlamp', category: 'Lighting'),
        PackingItem(id: 'dh6', name: 'Emergency Blanket', category: 'Safety'),
        PackingItem(id: 'dh11', name: 'First-Aid Kit', category: 'Safety'),
        PackingItem(id: 'dh7', name: 'Trekking Poles', category: 'Gear'),
      ],
    ];
  }

  /// Rebuilds the list for the chosen difficulty and keeps the ticks
  /// the user already made on items that stay in the list.
  void setDayHikeDifficulty(String difficulty) {
    final level = _normalizeDifficulty(difficulty);
    final packedIds = {
      for (final i in _dayHikeChecklist)
        if (i.isPacked) i.id,
    };
    final next = _buildDayHikeList(level);
    for (final item in next) {
      item.isPacked = packedIds.contains(item.id);
    }
    _dayHikeChecklist = next;
    _dayHikeDifficulty = level;
    notifyListeners();
  }

  /// Kept so older code that calls this name still works.
  void adaptDayHikeListForDifficulty(String difficulty) =>
      setDayHikeDifficulty(difficulty);

  void toggleDayHikeItem(String id) {
    final item = _dayHikeChecklist.firstWhere((element) => element.id == id);
    item.isPacked = !item.isPacked;
    notifyListeners();
  }

  int get packedDayHikeCount =>
      _dayHikeChecklist.where((i) => i.isPacked).length;

  // ---------------------------------------------------------------------
  // US35: invite friends. Kept in memory until the database phase.
  // ---------------------------------------------------------------------
  List<InviteModel> invitesFor(String tripId) =>
      List.unmodifiable(_invites[tripId] ?? const <InviteModel>[]);

  int _countStatus(String tripId, InviteStatus s) =>
      (_invites[tripId] ?? const <InviteModel>[])
          .where((i) => i.status == s)
          .length;

  int acceptedCount(String tripId) =>
      _countStatus(tripId, InviteStatus.accepted);
  int pendingCount(String tripId) =>
      _countStatus(tripId, InviteStatus.pending);

  /// Pending + accepted. Declined people do not use up a place.
  int activeInviteCount(String tripId) =>
      acceptedCount(tripId) + pendingCount(tripId);

  /// Returns an error message to show, or null when the invite was added.
  String? inviteFriend(String tripId, String raw) {
    final error = InviteValidator.validate(raw);
    if (error != null) return error;

    final id = InviteValidator.normalize(raw);
    final list = _invites.putIfAbsent(tripId, () => []);

    final existing = list.indexWhere((i) => i.id == id);
    if (existing != -1) {
      if (list[existing].status != InviteStatus.declined) {
        return 'You already invited this person';
      }
      list.removeAt(existing); // declined before, allow inviting again
    }

    if (activeInviteCount(tripId) >= maxParticipants) {
      return 'You can invite up to $maxParticipants participants';
    }

    final method = InviteValidator.methodOf(raw);
    list.add(InviteModel(
      id: id,
      contact: method == InviteMethod.username ? '@$id' : id,
      method: method,
      invitedAt: DateTime.now(),
    ));
    notifyListeners();
    return null;
  }

  /// The invited person accepts or declines.
  /// Until the backend exists the UI calls this from a debug-only menu.
  void respondToInvite(String tripId, String inviteId, {required bool accept}) {
    final list = _invites[tripId];
    if (list == null) return;
    final index = list.indexWhere((i) => i.id == inviteId);
    if (index == -1) return;
    list[index] = list[index].copyWith(
      status: accept ? InviteStatus.accepted : InviteStatus.declined,
    );
    notifyListeners();
  }

  void removeInvite(String tripId, String inviteId) {
    _invites[tripId]?.removeWhere((i) => i.id == inviteId);
    notifyListeners();
  }

  /// Moves the invites made on the draft to the trip that was just created.
  void moveInvites(String fromTripId, String toTripId) {
    final moving = _invites.remove(fromTripId);
    if (moving == null || moving.isEmpty) return;
    _invites.putIfAbsent(toTripId, () => []).addAll(moving);
    notifyListeners();
  }

  /// Old API, still used by older code. Throws when something is invalid.
  void inviteParticipants(String tripId, List<String> invites) {
    for (final contact in invites) {
      final error = inviteFriend(tripId, contact);
      if (error != null && error != 'You already invited this person') {
        throw ArgumentError(error);
      }
    }
  }

  List<String> getInvitedParticipants(String tripId) =>
      (_invites[tripId] ?? const <InviteModel>[])
          .map((i) => i.contact)
          .toList();

  // ---------------------------------------------------------------------
  // US38: weekend ride with a start time and an estimated ride time
  // ---------------------------------------------------------------------
  Future<String> planWeekendRide({
    required String userId,
    required String routeId,
    required String routeName,
    required DateTime startTime,
    required double routeDistanceKm,
    double avgSpeedKmh = 18.0,
  }) async {
    final duration = estimateRideDuration(routeDistanceKm, avgSpeedKmh);
    final estimatedEndTime = startTime.add(duration);

    final notes = 'Weekend Cycling Ride • Distance: ${routeDistanceKm.toStringAsFixed(1)}km • '
        'Avg Speed: ${avgSpeedKmh.toStringAsFixed(0)}km/h • '
        'Est. Duration: ${formatDuration(duration)}';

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
