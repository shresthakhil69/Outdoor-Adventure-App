/// How far an offline map download has got, counted in tiles.
class OfflineProgress {
  final int saved, failed, total;
  const OfflineProgress(
      {required this.saved, required this.failed, required this.total});

  /// 0..100, counting both saved and failed tiles as finished.
  double get percent =>
      total == 0 ? 0 : ((saved + failed) * 100 / total).clamp(0, 100).toDouble();

  /// True only when every tile is really on the phone.
  bool get isComplete => total > 0 && failed == 0 && saved >= total;
}
