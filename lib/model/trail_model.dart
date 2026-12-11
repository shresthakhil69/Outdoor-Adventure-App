/// One trail, as stored in the Firestore `trails` collection.
/// Numbers are stored as numbers (so we can filter), and the getters at the
/// bottom turn them into the text the cards show.
class TrailModel {
  final String id;
  final String name;
  final String subtitle;
  final String region;
  final String activity; // Hiking, Trekking, Cycling, Camping
  final String difficulty; // Easy, Moderate, Hard
  final double distanceKm;
  final double durationHours;
  final double elevationGainM;
  final double maxElevationM;
  final double lat;
  final double lng;
  final double rating;
  final int reviewCount;
  final List<String> tags; // e.g. Teahouse, Pilgrimage, Campsite
  final String description;
  final String? imageUrl; // asset path or https link

  const TrailModel({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.region,
    required this.activity,
    required this.difficulty,
    required this.distanceKm,
    required this.durationHours,
    required this.elevationGainM,
    required this.maxElevationM,
    required this.lat,
    required this.lng,
    this.rating = 0,
    this.reviewCount = 0,
    this.tags = const [],
    this.description = '',
    this.imageUrl,
  });

  factory TrailModel.fromMap(String id, Map<String, dynamic> m) => TrailModel(
    id: id,
    name: m['name'] as String,
    subtitle: (m['subtitle'] ?? '') as String,
    region: (m['region'] ?? '') as String,
    activity: m['activity'] as String,
    difficulty: m['difficulty'] as String,
    distanceKm: (m['distanceKm'] as num).toDouble(),
    durationHours: (m['durationHours'] as num).toDouble(),
    elevationGainM: (m['elevationGainM'] as num).toDouble(),
    maxElevationM: (m['maxElevationM'] as num).toDouble(),
    lat: (m['lat'] as num).toDouble(),
    lng: (m['lng'] as num).toDouble(),
    rating: ((m['rating'] ?? 0) as num).toDouble(),
    reviewCount: ((m['reviewCount'] ?? 0) as num).toInt(),
    tags: List<String>.from((m['tags'] ?? const <String>[]) as List),
    description: (m['description'] ?? '') as String,
    imageUrl: m['imageUrl'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'subtitle': subtitle,
    'region': region,
    'activity': activity,
    'difficulty': difficulty,
    'distanceKm': distanceKm,
    'durationHours': durationHours,
    'elevationGainM': elevationGainM,
    'maxElevationM': maxElevationM,
    'lat': lat,
    'lng': lng,
    'rating': rating,
    'reviewCount': reviewCount,
    'tags': tags,
    'description': description,
    'imageUrl': imageUrl,
  };

  // ---- Backward compatibility getters ------------------------------------
  String get title => name;
  String get location => region;
  int get elevationGainMeters => elevationGainM.round();
  double get estimatedHours => durationHours;
  String get difficultyLevel => difficulty;

  // ---- text for the cards -------------------------------------------------
  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km';

  String get elevationLabel => '+${_commas(elevationGainM.round())}m';

  String get durationLabel {
    if (durationHours >= 24) {
      final d = (durationHours / 24).round();
      return '$d day${d == 1 ? '' : 's'}';
    }
    // Round to whole minutes first, so 4.999 h reads "5h", not "4h 60m".
    final total = (durationHours * 60).round();
    final h = total ~/ 60;
    final m = total % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  /// What the difficulty level means, in plain words.
  String get difficultyDescription => switch (difficulty) {
    'Easy' => 'Gentle paths, suitable for beginners',
    'Moderate' => 'Steady climbs, needs reasonable fitness',
    'Hard' => 'Long, steep or high-altitude, needs experience',
    _ => '',
  };

  String get ratingLabel => rating.toStringAsFixed(1);

  String get reviewsLabel => reviewCount >= 1000
      ? '${(reviewCount / 1000).toStringAsFixed(1)}k'
      : '$reviewCount';
}

String _commas(int n) {
  final s = n.toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  return out.toString();
}
