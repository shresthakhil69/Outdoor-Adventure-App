import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../model/waypoint_model.dart';

/// Bottom sheet listing the user's waypoints (US23).
/// Biraj opens it from a button on the map:
///   showWaypointListSheet(context, waypoints: mapVm.waypoints, onSelect: (w) => moveMapTo(w));
Future<void> showWaypointListSheet(
  BuildContext context, {
  required List<WaypointModel> waypoints,
  void Function(WaypointModel waypoint)? onSelect,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('My waypoints (${waypoints.length})',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (waypoints.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No waypoints yet.\nLong-press the map to add one.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: waypoints.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final w = waypoints[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.mint,
                        child: Icon(Icons.flag, color: AppColors.primary),
                      ),
                      title: Text(w.title),
                      subtitle: Text(
                        w.description.isEmpty
                            ? '${w.latitude.toStringAsFixed(4)}, ${w.longitude.toStringAsFixed(4)}'
                            : w.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.of(sheetCtx).pop();
                        onSelect?.call(w);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
