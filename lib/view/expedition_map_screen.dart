import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../model/expedition_model.dart';
import '../model/marker_model.dart';
import '../model/trail_route.dart';
import '../repo/route_repo.dart';
import '../utils/directions_launcher.dart';
import '../viewmodel/trail_map_view_model.dart';
import '../widgets/trail_tile_layer.dart';

/// Map for one expedition: shows where the trailhead is, how far the user is
/// from it, and hands off to Google Maps for turn-by-turn navigation.
class ExpeditionMapScreen extends StatelessWidget {
  final ExpeditionModel expedition;

  /// Overridable so tests can run without Firebase.
  final RouteRepo? repo;
  final Future<bool> Function(double lat, double lng) directions;
  const ExpeditionMapScreen({
    super.key,
    required this.expedition,
    this.repo,
    this.directions = openDirections,
  });

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => TrailMapViewModel(repo: repo)..load(expedition.id),
        child: _MapView(expedition: expedition, directions: directions),
      );
}

class _MapView extends StatefulWidget {
  final ExpeditionModel expedition;
  final Future<bool> Function(double lat, double lng) directions;
  const _MapView({required this.expedition, required this.directions});

  @override
  State<_MapView> createState() => _MapViewState();
}

class _MapViewState extends State<_MapView> {
  /// Further than this, the map stays on the trail instead of zooming out
  /// to include the user.
  static const _nearbyKm = 100;

  static const _green = Color(0xFF1E4D2B);

  final MapController _map = MapController();
  late final TrailMapViewModel _vm = context.read<TrailMapViewModel>();
  bool _mapReady = false;
  LatLng? _me;
  String? _locationMessage = 'Finding your location…';

  /// The trailhead from the route data, or the expedition's own point.
  LatLng get _dest =>
      _vm.route?.trailhead ??
      LatLng(widget.expedition.lat, widget.expedition.lng);

  @override
  void initState() {
    super.initState();
    _vm.addListener(_fitCamera);
    _locate();
  }

  /// Show the whole route; include the user too when they are nearby.
  void _fitCamera() {
    if (!_mapReady) return;
    final r = _vm.route;
    final me = _me;
    final nearby = me != null && _distanceKm! <= _nearbyKm;
    if (r == null) {
      if (nearby) {
        _map.fitCamera(CameraFit.coordinates(
          coordinates: [me, _dest],
          padding: const EdgeInsets.all(60),
          maxZoom: 14,
        ));
      }
      return;
    }
    _map.fitCamera(CameraFit.coordinates(
      coordinates: [...r.route, if (nearby) me],
      padding: const EdgeInsets.fromLTRB(32, 32, 32, 240),
      maxZoom: 15,
    ));
  }

  /// "Distance 68 km • Moderate", leaving out anything unknown.
  static String _trailFacts(TrailRoute r) => [
        if (r.distanceKm != null)
          'Distance ${r.distanceKm!.toStringAsFixed(r.distanceKm! % 1 == 0 ? 0 : 1)} km',
        if (r.difficulty.isNotEmpty) r.difficulty,
      ].join(' • ');

  static IconData _poiIcon(String type) => switch (type) {
        'teahouse' => Icons.local_cafe,
        'viewpoint' => Icons.landscape,
        'water' => Icons.water_drop,
        'shelter' => Icons.cabin,
        _ => Icons.place,
      };

  static Color _poiColor(String type) => switch (type) {
        'teahouse' => const Color(0xFF7F2300),
        'viewpoint' => const Color(0xFF2C694E),
        'water' => const Color(0xFF1565C0),
        'shelter' => const Color(0xFF6D4C41),
        _ => const Color(0xFF414941),
      };

  void _showPoi(MarkerModel m) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(_poiIcon(m.type), color: _poiColor(m.type)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(m.title,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 18, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(m.type[0].toUpperCase() + m.type.substring(1),
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _poiColor(m.type))),
            if (m.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(m.description, style: GoogleFonts.plusJakartaSans(fontSize: 14)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _vm.removeListener(_fitCamera); // the provider disposes the ViewModel
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    setState(() => _locationMessage = 'Finding your location…');
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return _fail('Turn on location services to see your distance.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return _fail('Location permission denied.');
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _me = LatLng(pos.latitude, pos.longitude);
        _locationMessage = null;
      });
      _fitCamera();
    } catch (_) {
      _fail('Could not get your location.');
    }
  }

  void _fail(String msg) {
    if (mounted) setState(() => _locationMessage = msg);
  }

  double? get _distanceKm => _me == null
      ? null
      : Geolocator.distanceBetween(_me!.latitude, _me!.longitude,
              _dest.latitude, _dest.longitude) /
          1000;

  Future<void> _navigate() async {
    final ok = await widget.directions(_dest.latitude, _dest.longitude);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Could not open Google Maps.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the route arrives, so the pin and distance use it.
    context.watch<TrailMapViewModel>();
    final e = widget.expedition;
    final km = _distanceKm;
    return Scaffold(
      appBar: AppBar(
        title: Text(e.title,
            style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16)),
        backgroundColor: _green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: _dest,
              initialZoom: 11,
              onMapReady: () {
                _mapReady = true;
                _fitCamera();
              },
            ),
            children: [
              const TrailTiles(),
              ListenableBuilder(
                listenable: _vm,
                builder: (_, _) => PolylineLayer(polylines: [
                  if (_vm.route != null)
                    Polyline(
                        points: _vm.route!.route,
                        color: const Color(0xFFD84315),
                        borderColor: Colors.white,
                        borderStrokeWidth: 1.5,
                        strokeWidth: 4),
                ]),
              ),
              if (_me != null)
                PolylineLayer(polylines: [
                  Polyline(
                      points: [_me!, _dest],
                      color: _green.withValues(alpha: 0.6),
                      strokeWidth: 3,
                      pattern: StrokePattern.dashed(segments: const [8, 8])),
                ]),
              ListenableBuilder(
                listenable: _vm,
                builder: (_, _) => MarkerLayer(markers: [
                  for (final m in _vm.pois)
                    Marker(
                      point: LatLng(m.latitude, m.longitude),
                      width: 36,
                      height: 36,
                      child: GestureDetector(
                        onTap: () => _showPoi(m),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _poiColor(m.type),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(_poiIcon(m.type),
                              size: 18, color: Colors.white),
                        ),
                      ),
                    ),
                ]),
              ),
              MarkerLayer(markers: [
                Marker(
                  point: _dest,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(Icons.location_pin, color: Colors.red, size: 44),
                ),
                if (_me != null)
                  Marker(
                    point: _me!,
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
              ]),
            ],
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 12,
            child: SafeArea(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListenableBuilder(
                        listenable: _vm,
                        builder: (_, _) {
                          final r = _vm.route;
                          final facts = r == null ? '' : _trailFacts(r);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  r != null && r.name.isNotEmpty
                                      ? r.name
                                      : e.title,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(e.region,
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: const Color(0xFF414941))),
                              const SizedBox(height: 6),
                              if (_vm.isLoading)
                                const LinearProgressIndicator()
                              else
                                Text(
                                    r == null
                                        ? 'No route data for this trail yet.'
                                        : facts,
                                    style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: _green)),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.straighten, size: 18, color: _green),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              km != null
                                  ? '${km.toStringAsFixed(km < 10 ? 1 : 0)} km from you (straight line)'
                                  : _locationMessage ?? '',
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (_me == null)
                            TextButton(
                                onPressed: _locate, child: const Text('Retry')),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: _navigate,
                          icon: const Icon(Icons.navigation, size: 18),
                          label: const Text('Navigate in Google Maps'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
