import 'package:cloud_firestore/cloud_firestore.dart';

class TripModel {
  final String id;
  final String userId;
  final String trailId;
  final String tripName;
  final DateTime startDate;
  final DateTime endDate;
  final String itineraryNotes;
  final bool isCompleted;

  const TripModel({
    required this.id,
    required this.userId,
    required this.trailId,
    required this.tripName,
    required this.startDate,
    required this.endDate,
    required this.itineraryNotes,
    this.isCompleted = false,
  });

  factory TripModel.fromMap(Map<String, dynamic> map, String docId) {
    return TripModel(
      id: docId,
      userId: map['userId'] ?? '',
      trailId: map['trailId'] ?? '',
      tripName: map['tripName'] ?? '',
      startDate: (map['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (map['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      itineraryNotes: map['itineraryNotes'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  factory TripModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return TripModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'trailId': trailId,
      'tripName': tripName,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'itineraryNotes': itineraryNotes,
      'isCompleted': isCompleted,
    };
  }

  TripModel copyWith({
    String? id,
    String? userId,
    String? trailId,
    String? tripName,
    DateTime? startDate,
    DateTime? endDate,
    String? itineraryNotes,
    bool? isCompleted,
  }) {
    return TripModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      trailId: trailId ?? this.trailId,
      tripName: tripName ?? this.tripName,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      itineraryNotes: itineraryNotes ?? this.itineraryNotes,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
