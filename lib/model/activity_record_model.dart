import 'package:cloud_firestore/cloud_firestore.dart';

class ActivityRecordModel {
  final String id;
  final String userId;
  final String type; // 'hike' | 'ride'
  final String? trailId;
  final DateTime startTime;
  final DateTime endTime;
  final double distanceKm;
  final int durationSeconds;
  final double elevationGainM;
  final double avgSpeedKmh;
  final double maxSpeedKmh;

  const ActivityRecordModel({
    required this.id,
    required this.userId,
    required this.type,
    this.trailId,
    required this.startTime,
    required this.endTime,
    required this.distanceKm,
    required this.durationSeconds,
    required this.elevationGainM,
    required this.avgSpeedKmh,
    required this.maxSpeedKmh,
  });

  factory ActivityRecordModel.fromMap(Map<String, dynamic> map, String docId) {
    return ActivityRecordModel(
      id: docId,
      userId: map['userId'] ?? '',
      type: map['type'] ?? 'hike',
      trailId: map['trailId'] as String?,
      startTime: (map['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (map['endTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      distanceKm: (map['distanceKm'] as num?)?.toDouble() ?? 0.0,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      elevationGainM: (map['elevationGainM'] as num?)?.toDouble() ?? 0.0,
      avgSpeedKmh: (map['avgSpeedKmh'] as num?)?.toDouble() ?? 0.0,
      maxSpeedKmh: (map['maxSpeedKmh'] as num?)?.toDouble() ?? 0.0,
    );
  }

  factory ActivityRecordModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ActivityRecordModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'trailId': trailId,
      'startTime': Timestamp.fromDate(startTime),
      'endTime': Timestamp.fromDate(endTime),
      'distanceKm': distanceKm,
      'durationSeconds': durationSeconds,
      'elevationGainM': elevationGainM,
      'avgSpeedKmh': avgSpeedKmh,
      'maxSpeedKmh': maxSpeedKmh,
    };
  }
}
