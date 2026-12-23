import 'package:cloud_firestore/cloud_firestore.dart';

/// One personal record, e.g. "Longest distance" = 21.4 km.
/// StatsViewModel computes these from the user's activities.
class PersonalRecordModel {
  final String label;       // e.g. 'Longest distance'
  final double value;       // e.g. 21.4
  final String unit;        // e.g. 'km'
  final String activityId;  // the activity that set this record
  final DateTime achievedAt;

  const PersonalRecordModel({
    required this.label,
    required this.value,
    required this.unit,
    required this.activityId,
    required this.achievedAt,
  });

  factory PersonalRecordModel.fromMap(Map<String, dynamic> map) {
    return PersonalRecordModel(
      label: map['label'] as String? ?? '',
      value: (map['value'] as num?)?.toDouble() ?? 0,
      unit: map['unit'] as String? ?? '',
      activityId: map['activityId'] as String? ?? '',
      achievedAt: (map['achievedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'value': value,
      'unit': unit,
      'activityId': activityId,
      'achievedAt': Timestamp.fromDate(achievedAt),
    };
  }
}