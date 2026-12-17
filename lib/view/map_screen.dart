import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../model/trail_model.dart';
import '../viewmodel/trail_view_model.dart';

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
        backgroundColor: const Color(0xFF1E4D2B),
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
                    onTap: () => _showTrailSheet(context, t),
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

  /// Bottom sheet with basic trail info (replaces the removed TrailDetailScreen).
  void _showTrailSheet(BuildContext context, TrailModel trail) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              trail.name,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF191C1A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              trail.subtitle,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF414941),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _stat('Difficulty', trail.difficulty),
                _stat('Distance', trail.distanceLabel),
                _stat('Elev Gain', trail.elevationLabel),
                _stat('Duration', trail.durationLabel),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF414941),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF191C1A),
            ),
          ),
        ],
      ),
    );
  }
}
