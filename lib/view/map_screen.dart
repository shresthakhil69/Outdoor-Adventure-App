import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../viewmodel/trail_view_model.dart';
import 'trail_detail_screen.dart';

/// Interactive map (flutter_map + OpenStreetMap tiles) with one marker per trail.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  static const LatLng _kathmandu = LatLng(27.7172, 85.3240);

  @override
  Widget build(BuildContext context) {
    final trails = context.watch<TrailViewModel>().allTrails;
    final center =
        trails.isEmpty ? _kathmandu : LatLng(trails.first.lat, trails.first.lng);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Trail Map',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1E4D2B), // Dark green theme matching the app
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: center,
          initialZoom: trails.isEmpty ? 12.0 : 8.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.outdooradventure.outdoor_adventure',
          ),
          MarkerLayer(
            markers: [
              for (final t in trails)
                Marker(
                  point: LatLng(t.lat, t.lng),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TrailDetailScreen(trail: t),
                      ),
                    ),
                    child: const Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 40,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
