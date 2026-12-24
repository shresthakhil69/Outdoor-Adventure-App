import 'package:cloud_firestore/cloud_firestore.dart';

class MarkerModel {
  final String id;
  final String trailId;
  final String title;
  final String description;
  final double latitude;
  final double longitude;
  final String type; // e.g. "viewpoint", "campsite", "water", "peak", "shelter"

  const MarkerModel({
    required this.id,
    required this.trailId,
    required this.title,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.type,
  });

  factory MarkerModel.fromMap(Map<String, dynamic> map, String docId) {
    return MarkerModel(
      id: docId,
      trailId: map['trailId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] ?? 'point',
    );
  }

  factory MarkerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MarkerModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'trailId': trailId,
      'title': title,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
  }
}
