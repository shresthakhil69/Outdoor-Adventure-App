import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../constants/map_config.dart';
import '../repo/offline_map_repo.dart';

/// The one tile layer every trail map uses.
/// With [useCache] (default) tiles you view are saved for offline use and
/// downloaded offline maps are read automatically.
TileLayer buildTrailTileLayer(
        {bool useCache = true, ErrorTileCallBack? onTileError}) =>
    TileLayer(
      urlTemplate: MapConfig.tileUrl,
      userAgentPackageName: MapConfig.userAgent,
      tileProvider: useCache ? OfflineMapRepo.browseProvider() : null,
      errorTileCallback: onTileError,
      // Forget failed tiles once off screen, so they are tried again later.
      evictErrorTileStrategy: EvictErrorTileStrategy.notVisibleRespectMargin,
    );

/// Map tiles for a screen. When a tile is neither cached nor reachable, the
/// area stays blank and a short note explains why.
class TrailTiles extends StatefulWidget {
  static const missingMessage =
      "Some map areas aren't saved for offline use.";

  const TrailTiles({super.key});

  @override
  State<TrailTiles> createState() => _TrailTilesState();
}

class _TrailTilesState extends State<TrailTiles> {
  static const _noteTime = Duration(seconds: 5);

  bool _missing = false;
  Timer? _hide;

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!mounted) return;
    _hide?.cancel();
    _hide = Timer(_noteTime, () => setState(() => _missing = false));
    if (!_missing) setState(() => _missing = true);
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
        children: [
          buildTrailTileLayer(onTileError: _onTileError),
          if (_missing)
            Align(
              alignment: Alignment.topCenter,
              child: Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.cloud_off_outlined, size: 18),
                      SizedBox(width: 8),
                      Flexible(child: Text(TrailTiles.missingMessage)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
}
