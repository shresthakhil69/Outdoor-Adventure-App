import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../model/expedition_model.dart';
import '../model/trail_model.dart';
import '../services/app_language.dart';
import '../viewmodel/trail_view_model.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_top_bar.dart';
import 'expedition_detail_screen.dart';

class _HomeColors {
  static const bg = Color(0xFFF8FAF6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F4F0);
  static const chip = Color(0xFFE7E9E5);
  static const text = Color(0xFF191C1A);
  static const textSoft = Color(0xFF414941);
  static const hint = Color(0xFF717970);
  static const primary = Color(0xFF1E4D2B);
  static const accent = Color(0xFF2C694E);
  static const mint = Color(0xFFAEEECB);
  static const mintText = Color(0xFF316E52);
  static const danger = Color(0xFF7F2300);
  static const star = Color(0xFFF59E0B);
}

TextStyle _t(double size, FontWeight w,
        {Color color = _HomeColors.text, double? height, double? spacing}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: w,
      color: color,
      height: height != null ? height / size : null,
      letterSpacing: spacing,
    );

const _cardShadow = [
  BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _activeFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TrailViewModel>().loadTrails();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<TrailModel> _filterTrails(List<TrailModel> trails) {
    return trails.where((t) {
      if (_query.isNotEmpty &&
          !t.title.toLowerCase().contains(_query.toLowerCase()) &&
          !t.location.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      if (_activeFilter == 'Trekking' && t.distanceKm < 50) return false;
      if (_activeFilter == 'Passes' && t.elevationGainMeters < 5000) return false;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TrailViewModel>();
    final trails = _filterTrails(viewModel.allTrails);

    return Scaffold(
      backgroundColor: _HomeColors.bg,
      appBar: const AppTopBar(),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) {
          if (i == 4) {
            Navigator.pushNamed(context, '/settings');
          } else {
            setState(() => _navIndex = i);
          }
        },
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 16, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildWelcomeHeader(context),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _SearchBar(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            const SizedBox(height: 12),
            _buildFilterChips(),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _AdvisoryBanner(
                title: 'Weather Advisory',
                updated: 'Updated 15m ago',
                message:
                    'Thorong La Pass (5,416m) — Heavy snowfall warning above 4,800m. Technical crampons required.',
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                AppLanguage.tr(context, 'savedTrails'),
                style: _t(18, FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            if (viewModel.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (trails.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No trails found matching your filter.',
                    style: _t(14, FontWeight.w500, color: _HomeColors.textSoft),
                  ),
                ),
              )
            else
              SizedBox(
                height: 318,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: trails.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (_, i) => _TrailCard(trail: trails[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _HomeColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x201E4D2B),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLanguage.tr(context, 'homeWelcome'),
                style: _t(20, FontWeight.w700, color: Colors.white),
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/settings'),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.settings, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        AppLanguage.tr(context, 'settingsTitle'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            AppLanguage.tr(context, 'homeSubtitle'),
            style: _t(12, FontWeight.w400, color: Colors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Trekking', 'MTB', 'Camp', 'Passes'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: filters.map((f) {
          final isSelected = _activeFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(f),
              selected: isSelected,
              selectedColor: _HomeColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : _HomeColors.text,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) => setState(() => _activeFilter = f),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: _HomeColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: _cardShadow,
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 22, color: _HomeColors.hint),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: _t(14, FontWeight.w400),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: 'Search trails, peaks, teahouses...',
                hintStyle: _t(14, FontWeight.w400, color: _HomeColors.hint),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvisoryBanner extends StatelessWidget {
  final String title;
  final String updated;
  final String message;

  const _AdvisoryBanner({
    required this.title,
    required this.updated,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD1C1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Color(0xFF7F2300), size: 20),
              const SizedBox(width: 8),
              Text(title,
                  style: _t(14, FontWeight.w700, color: const Color(0xFF7F2300))),
              const Spacer(),
              Text(updated,
                  style: _t(11, FontWeight.w500, color: const Color(0xFF7F2300))),
            ],
          ),
          const SizedBox(height: 8),
          Text(message,
              style: _t(12, FontWeight.w400, color: const Color(0xFF591600))),
        ],
      ),
    );
  }
}

class _TrailCard extends StatelessWidget {
  final TrailModel trail;

  const _TrailCard({required this.trail});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _HomeColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 140,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                (trail.imageUrl != null && trail.imageUrl!.isNotEmpty)
                    ? trail.imageUrl!
                    : 'assets/images/login_banner.jpg',
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) =>
                    Container(color: _HomeColors.chip),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(trail.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(15, FontWeight.w700)),
          const SizedBox(height: 2),
          Text(trail.location,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(11, FontWeight.w500, color: _HomeColors.textSoft)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _HomeColors.surfaceLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${trail.distanceKm.toInt()} km', style: _t(11, FontWeight.w600)),
                Text('+${trail.elevationGainMeters}m',
                    style: _t(11, FontWeight.w600, color: _HomeColors.accent)),
                Text(AppLanguage.tr(context, 'readyOffline'),
                    style: _t(10, FontWeight.w600, color: _HomeColors.mintText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
