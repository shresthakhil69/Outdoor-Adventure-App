/// US38: ride time = distance / average speed.
Duration estimateRideDuration(double distanceKm, double avgSpeedKmh) {
  if (distanceKm <= 0 || avgSpeedKmh <= 0) return Duration.zero;
  return Duration(minutes: (distanceKm / avgSpeedKmh * 60).round());
}

/// 150 minutes -> "2h 30m", 45 minutes -> "45m", 120 minutes -> "2h".
String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}
