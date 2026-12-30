import 'package:flutter/material.dart';

/// Icon, colour and label for each MarkerModel.type (US24).
/// Known types: viewpoint, campsite, water, peak, shelter, teahouse, reststop.
/// Anything else falls back to a plain pin.
class MarkerStyle {
  const MarkerStyle._();

  /// Types shown in the legend, in order.
  static const legendTypes = <String>[
    'campsite',
    'water',
    'shelter',
    'teahouse',
    'viewpoint',
    'peak',
  ];

  static IconData iconFor(String type) {
    switch (type) {
      case 'campsite':
        return Icons.cabin;
      case 'water':
        return Icons.water_drop;
      case 'shelter':
      case 'reststop':
        return Icons.night_shelter;
      case 'teahouse':
        return Icons.local_cafe;
      case 'viewpoint':
        return Icons.visibility;
      case 'peak':
        return Icons.landscape;
      default:
        return Icons.place;
    }
  }

  static Color colorFor(String type) {
    switch (type) {
      case 'campsite':
        return const Color(0xFF2C694E);
      case 'water':
        return const Color(0xFF1E6FA8);
      case 'shelter':
      case 'reststop':
        return const Color(0xFF7F5A2A);
      case 'teahouse':
        return const Color(0xFFB4541A);
      case 'viewpoint':
        return const Color(0xFF6A4C93);
      case 'peak':
        return const Color(0xFF414941);
      default:
        return const Color(0xFF717970);
    }
  }

  static String labelFor(String type) {
    switch (type) {
      case 'campsite':
        return 'Campsite';
      case 'water':
        return 'Water';
      case 'shelter':
        return 'Shelter';
      case 'reststop':
        return 'Rest stop';
      case 'teahouse':
        return 'Teahouse';
      case 'viewpoint':
        return 'Viewpoint';
      case 'peak':
        return 'Peak';
      default:
        return 'Point';
    }
  }
}

/// Round coloured badge with the icon for a marker type.
/// Use it as the child of a flutter_map Marker.
class MarkerIcon extends StatelessWidget {
  final String type;
  final double size;
  const MarkerIcon({super.key, required this.type, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MarkerStyle.colorFor(type),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Icon(MarkerStyle.iconFor(type), size: size * 0.55, color: Colors.white),
    );
  }
}
