import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'marker_icon.dart';

/// Legend with one chip per marker type (US24).
/// Tapping a chip shows or hides that type on the map.
///
/// It takes plain values so it does not depend on MapViewModel yet.
/// Biraj connects it like this once MapViewModel is merged:
///   MapLegend(
///     visibleTypes: mapVm.visibleTypes,
///     onToggle: mapVm.toggleType,
///   )
class MapLegend extends StatelessWidget {
  final Set<String> visibleTypes;
  final ValueChanged<String> onToggle;
  final List<String> types;

  const MapLegend({
    super.key,
    required this.visibleTypes,
    required this.onToggle,
    this.types = MarkerStyle.legendTypes,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: types.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final type = types[i];
          final on = visibleTypes.contains(type);
          final color = MarkerStyle.colorFor(type);
          return GestureDetector(
            onTap: () => onToggle(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: on ? Colors.white : AppColors.neutralPill,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: on ? color : Colors.transparent),
                boxShadow: on
                    ? const [
                        BoxShadow(
                            color: Color(0x1A000000),
                            blurRadius: 3,
                            offset: Offset(0, 1))
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(MarkerStyle.iconFor(type),
                      size: 16, color: on ? color : AppColors.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    MarkerStyle.labelFor(type),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: on ? AppColors.textDark : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
