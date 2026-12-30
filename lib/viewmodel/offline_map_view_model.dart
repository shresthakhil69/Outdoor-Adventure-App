import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/offline_progress.dart';
import '../model/trail_route.dart';
import '../repo/offline_map_repo.dart';
import '../widgets/trail_tile_layer.dart';

enum OfflineState { unavailable, notDownloaded, downloading, downloaded, failed }

/// Download state of the offline map of one trail (feature 6).
class OfflineMapViewModel extends ChangeNotifier {
  static const storageMessage =
      'Not enough storage. Free some space and try again.';

  final OfflineMapRepo _repo;
  OfflineMapViewModel({OfflineMapRepo? repo}) : _repo = repo ?? OfflineMapRepo();

  OfflineState _state = OfflineState.notDownloaded;
  OfflineProgress _progress =
      const OfflineProgress(saved: 0, failed: 0, total: 0);
  double _sizeMb = 0;
  int _tiles = 0;
  String? _message;
  String? _trailId;
  StreamSubscription<OfflineProgress>? _sub;
  bool _starting = false;
  bool _disposed = false;

  OfflineState get state => _state;
  OfflineProgress get progress => _progress;

  /// Measured size and tile count of the downloaded map.
  double get sizeMb => _sizeMb;
  int get tileCount => _tiles;
  String? get message => _message;

  /// Looks up whether this trail is already downloaded.
  Future<void> load(String trailId) async {
    _trailId = trailId;
    try {
      if (!_repo.isAvailable) {
        _state = OfflineState.unavailable;
      } else if (await _repo.isDownloaded(trailId)) {
        await _measure(trailId);
        _state = OfflineState.downloaded;
      }
    } catch (e) {
      debugPrint('Could not check the offline map: $e');
    }
    _notify();
  }

  /// Downloads the trail's bounding box (zoom 10 up to 16, reduced if the
  /// area is too big) and reports progress.
  Future<void> download(TrailRoute? route) async {
    if (_starting || _state == OfflineState.downloading) return;
    _message = null;
    if (!_repo.isAvailable) {
      return _reject('Offline maps are not supported on this device.');
    }
    if (!_repo.canDownload) {
      return _reject('Add a MapTiler key (MAPTILER_KEY) to download maps.');
    }
    if (route == null) return _reject('This trail has no map data yet.');

    _starting = true;
    try {
      final layer = buildTrailTileLayer(useCache: false);
      final plan = await _repo.plan(route, layer);
      final stream = await _repo.download(route, plan, layer);
      if (_disposed) return;

      _state = OfflineState.downloading;
      _progress = OfflineProgress(saved: 0, failed: 0, total: plan.tileCount);
      _notify();

      _sub = stream.listen(
        (p) {
          _progress = p;
          _notify();
        },
        onError: (Object e) => _fail(_describe(e)),
        onDone: () => _finish(route.trailId),
        cancelOnError: true,
      );
    } catch (e) {
      _fail(_describe(e));
    } finally {
      _starting = false;
    }
  }

  Future<void> _finish(String trailId) async {
    if (_state != OfflineState.downloading) return; // cancelled or failed
    final p = _progress;
    if (!p.isComplete) {
      return _fail(p.saved == 0
          ? 'Nothing was downloaded. Check your internet connection and map key.'
          : 'Only ${p.saved} of ${p.total} tiles downloaded. Tap to try again.');
    }
    try {
      await _repo.markComplete(trailId);
      await _measure(trailId);
      _state = OfflineState.downloaded;
      _notify();
    } catch (e) {
      _fail(_describe(e));
    }
  }

  Future<void> _measure(String trailId) async {
    _sizeMb = await _repo.sizeMb(trailId);
    _tiles = await _repo.tileCount(trailId);
  }

  static String _describe(Object e) {
    debugPrint('Offline map download failed: $e');
    final text = e.toString().toLowerCase();
    final full = text.contains('no space') ||
        text.contains('errno = 28') ||
        text.contains('db full') ||
        text.contains('dbfull');
    return full ? storageMessage : 'Download failed. Check your connection.';
  }

  /// A download that could not even be started.
  void _reject(String msg) {
    _message = msg;
    _notify();
  }

  void _fail(String msg) {
    _message = msg;
    _state = OfflineState.failed;
    _notify();
  }

  Future<void> cancel() async {
    final id = _trailId;
    if (id == null || _state != OfflineState.downloading) return;
    _state = OfflineState.notDownloaded;
    _notify();
    try {
      await _repo.cancel(id);
      await _sub?.cancel();
      await _repo.delete(id); // do not keep half a map
    } catch (e) {
      debugPrint('Could not clean up the cancelled download: $e');
    }
  }

  /// Removes the downloaded map. Returns false if that failed.
  Future<bool> delete() async {
    final id = _trailId;
    if (id == null) return false;
    try {
      await _repo.delete(id);
    } catch (e) {
      debugPrint('Could not delete the offline map: $e');
      return false;
    }
    _sizeMb = 0;
    _tiles = 0;
    _state = OfflineState.notDownloaded;
    _notify();
    return true;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    final id = _trailId;
    final running = _state == OfflineState.downloading;
    _disposed = true;
    if (running && id != null) _repo.cancel(id);
    _sub?.cancel();
    super.dispose();
  }
}
