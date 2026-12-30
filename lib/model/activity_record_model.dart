import 'package:cloud_firestore/cloud_firestore.dart';

/// One recorded hike or ride, stored in users/{uid}/activities.
class ActivityRecordModel {
  final String id;
  final String userId;
  final String type; // 'hike' or 'ride'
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
    double number(String key) => (map[key] as num?)?.toDouble() ?? 0;
    // A record without real times is broken, so it throws instead of
    // being shown with a made up date.
    return ActivityRecordModel(
      id: docId,
      userId: map['userId'] as String? ?? '',
      type: map['type'] as String? ?? 'hike',
      trailId: map['trailId'] as String?,
      startTime: (map['startTime'] as Timestamp).toDate(),
      endTime: (map['endTime'] as Timestamp).toDate(),
      distanceKm: number('distanceKm'),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      elevationGainM: number('elevationGainM'),
      avgSpeedKmh: number('avgSpeedKmh'),
      maxSpeedKmh: number('maxSpeedKmh'),
    );
  }

  Map<String, dynamic> toMap() => {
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
