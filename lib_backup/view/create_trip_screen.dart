
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';
import '../widgets/day_hike_packing_card.dart';
import '../widgets/invite_friends_card.dart';
import '../widgets/weekend_ride_card.dart';

/// S09 Create trip: the parts for US34 (day-hike packing list),
/// US35 (invite friends) and US38 (weekend ride).
///
/// If a teammate already has an S09 screen, do not use this file. Just drop
/// DayHikePackingCard, WeekendRideCard and InviteFriendsCard into it.
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.initialMode = 0});

  /// 0 = day hike, 1 = weekend ride
  final int initialMode;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../viewmodel/trail_view_model.dart';
import '../viewmodel/trip_view_model.dart';

/// US31: create a multi-day adventure (name, trail, start and end date).
/// Saving calls TripViewModel.createTrip for the logged-in user.
class CreateTripScreen extends StatefulWidget {
  /// Optional: pre-select a trail (for example when opened from a trail card).
  final String? initialTrailId;

  const CreateTripScreen({super.key, this.initialTrailId});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  late int _mode = widget.initialMode; // 0 = day hike, 1 = weekend ride
  static const _primary = Color(0xFF1E4D2B);
  static const _bg = Color(0xFFF8FAF6);
  static const _hint = Color(0xFF717970);

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  late String? _trailId = widget.initialTrailId;
  DateTime? _start;
  DateTime? _end;
  String? _dateError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final trails = context.read<TrailViewModel>();
      if (trails.allTrails.isEmpty) trails.loadTrails();
      final vm = context.read<TrailViewModel>();
      if (vm.allTrails.isEmpty) vm.loadTrails();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: Text('Create trip', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Day hike'),
                avatar: const Icon(Icons.hiking, size: 18),
                selected: _mode == 0,
                selectedColor: AppColors.mint,
                onSelected: (_) => setState(() => _mode = 0),
              ),
              ChoiceChip(
                label: const Text('Weekend ride'),
                avatar: const Icon(Icons.directions_bike, size: 18),
                selected: _mode == 1,
                selectedColor: AppColors.mint,
                onSelected: (_) => setState(() => _mode = 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_mode == 0) const DayHikePackingCard() else const WeekendRideCard(),
          const SizedBox(height: 16),
          const InviteFriendsCard(tripId: TripViewModel.draftTripId),
        ],
      ),
    );
  }
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  TextStyle _t(double size, FontWeight w, {Color color = Colors.black87}) =>
      GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: w, color: color);

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickDate({required bool isStart}) async {
    final today = DateTime.now();
    final first = DateTime(today.year, today.month, today.day);
    final initial = isStart
        ? (_start ?? first)
        : (_end ?? _start ?? first);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: isStart ? first : (_start ?? first),
      lastDate: first.add(const Duration(days: 730)),
    );
    if (picked == null) return;
    setState(() {
      _dateError = null;
      if (isStart) {
        _start = picked;
        // keep the end date valid
        if (_end != null && _end!.isBefore(picked)) _end = null;
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _save() async {
    final okForm = _formKey.currentState!.validate();
    String? dateError;
    if (_start == null || _end == null) {
      dateError = 'Choose a start and an end date';
    } else if (_end!.isBefore(_start!)) {
      dateError = 'End date cannot be before the start date';
    }
    setState(() => _dateError = dateError);
    if (!okForm || dateError != null) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to plan a trip')),
      );
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      final name = _nameCtrl.text.trim();
      await context.read<TripViewModel>().createTrip(
            userId: uid,
            trailId: _trailId!,
            tripName: name,
            startDate: _start!,
            endDate: _end!,
            itineraryNotes: '',
          );
      messenger.showSnackBar(SnackBar(content: Text('Trip "$name" created')));
      navigator.maybePop();
    } on ArgumentError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${e.message}')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save the trip. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TrailViewModel>();
    final trails = vm.allTrails;
    final days = (_start != null && _end != null && !_end!.isBefore(_start!))
        ? _end!.difference(_start!).inDays + 1
        : null;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: Text('Plan a trip', style: _t(18, FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trip name', style: _t(13, FontWeight.w600)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _decoration('e.g. Annapurna with friends'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a trip name'
                      : null,
                ),
                const SizedBox(height: 20),
                Text('Trail', style: _t(13, FontWeight.w600)),
                const SizedBox(height: 8),
                if (vm.loading && trails.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  DropdownButtonFormField<String>(
                    initialValue: _trailId,
                    isExpanded: true,
                    decoration: _decoration('Choose a trail'),
                    items: [
                      for (final t in trails)
                        DropdownMenuItem(
                          value: t.id,
                          child: Text(t.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _trailId = v),
                    validator: (v) => v == null ? 'Please choose a trail' : null,
                  ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _DateBox(
                        label: 'Start date',
                        value: _start == null ? null : _fmt(_start!),
                        onTap: () => _pickDate(isStart: true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DateBox(
                        label: 'End date',
                        value: _end == null ? null : _fmt(_end!),
                        onTap: () => _pickDate(isStart: false),
                      ),
                    ),
                  ],
                ),
                if (days != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text('$days day${days == 1 ? '' : 's'}',
                        style: _t(12, FontWeight.w600, color: _primary)),
                  ),
                if (_dateError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(_dateError!,
                        style: _t(12, FontWeight.w500, color: Colors.red[800]!)),
                  ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: _primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999)),
                    ),
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text('Create trip',
                            style: _t(15, FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: _t(14, FontWeight.w400, color: _hint),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );
}

class _DateBox extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;
  const _DateBox({required this.label, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.plusJakartaSans(
                fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today,
                    size: 18, color: Color(0xFF2C694E)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    value ?? 'Select',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: value == null
                          ? const Color(0xFF717970)
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

  @override
  State<StatefulWidget> createState() {
    // TODO: implement createState
    throw UnimplementedError();
  }
