import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:latlong2/latlong.dart';

import '../constants/map_config.dart';
import '../model/offline_progress.dart';
import '../model/trail_route.dart';

/// Result of preparing a download: what will be fetched.
class OfflinePlan {
  final int minZoom, maxZoom, tileCount;
  const OfflinePlan(this.minZoom, this.maxZoom, this.tileCount);
}

/// Tile caching (feature 5) and offline downloads (feature 6), via FMTC.
///
///  * Every tile you look at is saved in the `viewed_tiles` store.
///  * "Download offline map" saves the trail's bounding box into its own
///    store `offline_<trailId>`, so its real size can be measured.
class OfflineMapRepo {
  static const viewedStore = 'viewed_tiles';
  static String storeFor(String trailId) => 'offline_$trailId';

  /// Keeps one download from fetching millions of tiles (and from using up
  /// the map provider's free quota).
  static const maxTiles = 20000;

  /// The automatic cache keeps at most this many tiles; the oldest are removed
  /// first. Downloaded offline maps have their own stores and are not limited.
  static const maxViewedTiles = 4000;
  static const minZoom = 10;
  static const targetMaxZoom = 16;

  static bool _ready = false;

  /// False when the tile cache could not start.
  bool get isAvailable => _ready;

  /// Bulk downloads need a provider key; the public OSM server forbids them.
  bool get canDownload => MapConfig.hasKey;

  /// Call once at app start. Never throws; the maps still work online
  /// if caching cannot start (for example on web).
  static Future<void> init() async {
    if (kIsWeb) return;
    try {
      await FMTCObjectBoxBackend().initialise();
      const viewed = FMTCStore(viewedStore);
      await viewed.manage.create(maxLength: maxViewedTiles);
      // Also applies the limit to a store created before there was one.
      await viewed.manage.setMaxLength(maxViewedTiles);
      _ready = true;
    } catch (e) {
      debugPrint('Offline maps unavailable: $e');
    }
  }

  /// Tile provider that caches every viewed tile and also reads any
  /// downloaded offline map. Null when caching is unavailable.
  static TileProvider? browseProvider() {
    if (!_ready) return null;
    return FMTCTileProvider(
      stores: const {viewedStore: BrowseStoreStrategy.readUpdateCreate},
      otherStoresStrategy: BrowseStoreStrategy.read,
    );
  }

  LatLngBounds _bounds(TrailRoute r) => LatLngBounds(
      LatLng(r.bbox[1], r.bbox[0]), LatLng(r.bbox[3], r.bbox[2]));

  DownloadableRegion _region(TrailRoute r, int maxZoom, TileLayer layer) =>
      RectangleRegion(_bounds(r))
          .toDownloadable(minZoom: minZoom, maxZoom: maxZoom, options: layer);

  /// Picks the highest zoom (10..16) that keeps the download under [maxTiles].
  Future<OfflinePlan> plan(TrailRoute r, TileLayer layer) async {
    final store = FMTCStore(storeFor(r.trailId));
    var zoom = targetMaxZoom;
    var count = await store.download.countTiles(_region(r, zoom, layer));
    while (count > maxTiles && zoom > minZoom) {
      zoom--;
      count = await store.download.countTiles(_region(r, zoom, layer));
    }
    return OfflinePlan(minZoom, zoom, count);
  }

  Future<bool> isDownloaded(String trailId) async {
    if (!_ready) return false;
    final store = FMTCStore(storeFor(trailId));
    if (!await store.manage.ready) return false;
    return (await store.metadata.read)['complete'] == 'true';
  }

  /// Number of tiles actually stored for this trail.
  Future<int> tileCount(String trailId) async {
    final store = FMTCStore(storeFor(trailId));
    if (!await store.manage.ready) return 0;
    return store.stats.length;
  }

  /// Real size on disk, in megabytes.
  Future<double> sizeMb(String trailId) async {
    final store = FMTCStore(storeFor(trailId));
    if (!await store.manage.ready) return 0;
    return (await store.stats.size) / 1024; // FMTC reports KiB
  }

  /// Starts the download and returns its progress. Tiles already saved by an
  /// earlier attempt are not fetched again.
  Future<Stream<OfflineProgress>> download(
      TrailRoute r, OfflinePlan plan, TileLayer layer) async {
    final store = FMTCStore(storeFor(r.trailId));
    await store.manage.create();
    await store.metadata.remove(key: 'complete');
    final result = store.download.startForeground(
      region: _region(r, plan.maxZoom, layer),
      skipExistingTiles: true,
      skipSeaTiles: false,
      instanceId: r.trailId,
    );
    return result.downloadProgress.map((p) => OfflineProgress(
          saved: p.successfulTilesCount + p.existingTilesCount,
          failed: p.failedTilesCount,
          total: p.maxTilesCount,
        ));
  }

  Future<void> markComplete(String trailId) => FMTCStore(storeFor(trailId))
      .metadata
      .set(key: 'complete', value: 'true');

  Future<void> cancel(String trailId) =>
      FMTCStore(storeFor(trailId)).download.cancel(instanceId: trailId);

  Future<void> delete(String trailId) =>
      FMTCStore(storeFor(trailId)).manage.delete();
}
