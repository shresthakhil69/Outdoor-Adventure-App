import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String id;
  final String userId;
  final String trailId;
  final DateTime addedAt;

  const FavoriteModel({
    required this.id,
    required this.userId,
    required this.trailId,
    required this.addedAt,
  });

  factory FavoriteModel.fromMap(Map<String, dynamic> map, String docId) {
    return FavoriteModel(
      id: docId,
      userId: map['userId'] ?? '',
      trailId: map['trailId'] ?? '',
      addedAt: (map['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  factory FavoriteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return FavoriteModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'trailId': trailId,
      'addedAt': Timestamp.fromDate(addedAt),
    };
  }
}
