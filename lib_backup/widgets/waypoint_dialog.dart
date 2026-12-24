import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// What the user typed in the waypoint dialog.
class WaypointInput {
  final String title;
  final String description;
  const WaypointInput(this.title, this.description);
}

/// Asks for a waypoint name and note (US23). Returns null if cancelled.
///
/// Biraj calls it from the map's long-press:
///   final input = await showWaypointDialog(context, latitude: p.latitude, longitude: p.longitude);
///   if (input != null) mapVm.addWaypoint(userId: uid, title: input.title, ...);
Future<WaypointInput?> showWaypointDialog(
  BuildContext context, {
  double? latitude,
  double? longitude,
}) {
  return showDialog<WaypointInput>(
    context: context,
    builder: (_) => _WaypointDialog(latitude: latitude, longitude: longitude),
  );
}

class _WaypointDialog extends StatefulWidget {
  final double? latitude;
  final double? longitude;
  const _WaypointDialog({this.latitude, this.longitude});

  @override
  State<_WaypointDialog> createState() => _WaypointDialogState();
}

class _WaypointDialogState extends State<_WaypointDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _note = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context)
        .pop(WaypointInput(_title.text.trim(), _note.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final hasPos = widget.latitude != null && widget.longitude != null;
    return AlertDialog(
      title: const Text('Add waypoint'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasPos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${widget.latitude!.toStringAsFixed(5)}, ${widget.longitude!.toStringAsFixed(5)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              TextFormField(
                controller: _title,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _note,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Note (optional)'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
