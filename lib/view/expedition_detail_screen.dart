import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../model/expedition_model.dart';
import '../viewmodel/offline_map_view_model.dart';
import '../viewmodel/trail_favorite_view_model.dart';
import '../viewmodel/trail_map_view_model.dart';
import 'expedition_map_screen.dart';
import '../utils/directions_launcher.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_top_bar.dart';

/// S08 – Trail Details. Opened from "Load Expedition GPX" on the home screen.
/// Uses the SAME AppTopBar / AppBottomNav as every other screen.

class _C {
  static const bg = Color(0xFFF8FAF6);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F4F0);
  static const chip = Color(0xFFE7E9E5);
  static const text = Color(0xFF191C1A);
  static const textSoft = Color(0xFF414941);
  static const primary = Color(0xFF1E4D2B);
  static const deep = Color(0xFF023616);
  static const accent = Color(0xFF2C694E);
  static const mint = Color(0xFFAEEECB);
  static const mintText = Color(0xFF316E52);
  static const danger = Color(0xFF7F2300);
  static const advisoryBg = Color(0xFFFFDBD0);
  static const advisoryTitle = Color(0xFF390B00);
  static const advisoryText = Color(0xFF842500);
  static const star = Color(0xFFF59E0B);
}

TextStyle _t(double size, FontWeight w,
    {Color color = _C.text, double? height, double? spacing}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: w,
      color: color,
      height: height != null ? height / size : null,
      letterSpacing: spacing,
    );

const _shadow = [
  BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
];

class ExpeditionDetailScreen extends StatefulWidget {
  final ExpeditionModel expedition;

  /// Overridable so tests can run without Firebase.
  final TrailFavoriteViewModel Function()? createFavorites;
  const ExpeditionDetailScreen(
      {super.key, required this.expedition, this.createFavorites});

  @override
  State<ExpeditionDetailScreen> createState() => _ExpeditionDetailScreenState();
}

class _ExpeditionDetailScreenState extends State<ExpeditionDetailScreen> {
  static const _tabs = [
    (Icons.info_outline, 'Overview'),
    (Icons.show_chart, 'Elevation & Route'),
    (Icons.rate_review_outlined, 'Reviews'),
    (Icons.backpack_outlined, 'Expedition'),
  ];

  int _tab = 0;
  final OfflineMapViewModel _offline = OfflineMapViewModel();
  final TrailMapViewModel _trail = TrailMapViewModel(); // for the trailhead
  late final TrailFavoriteViewModel _favorites =
      widget.createFavorites?.call() ?? TrailFavoriteViewModel();
  final Set<String> _packed = {};

  ExpeditionModel get e => widget.expedition;

  @override
  void initState() {
    super.initState();
    _favorites.addListener(_showFavoriteError);
    _favorites.watch(e.id);
    _offline.addListener(_showDownloadError);
    _offline.load(e.id);
    _trail.load(e.id);
  }

  @override
  void dispose() {
    _offline.dispose();
    _trail.dispose();
    _favorites.dispose();
    super.dispose();
  }

  Future<void> _onOfflineTap() async {
    if (_offline.state == OfflineState.downloading) {
      await _offline.cancel();
      _toast('Download cancelled');
      return;
    }
    if (_offline.state == OfflineState.downloaded) {
      return _showOfflineMap();
    }
    if (_trail.isLoading) return _toast('Map data is still loading.');
    await _offline.download(_trail.route);
    // Failures during a download are shown by _showDownloadError.
    final message = _offline.message;
    if (mounted &&
        message != null &&
        _offline.state != OfflineState.downloading &&
        _offline.state != OfflineState.failed) {
      _toast(message);
    }
  }

  OfflineState? _lastOfflineState;

  void _showDownloadError() {
    final state = _offline.state;
    if (mounted &&
        state == OfflineState.failed &&
        _lastOfflineState != OfflineState.failed) {
      _toast(_offline.message ?? 'Download failed.');
    }
    _lastOfflineState = state;
  }

  Future<void> _showOfflineMap() async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Offline map saved'),
        content: Text('${_offline.tileCount} tiles, '
            '${_offline.sizeMb.toStringAsFixed(1)} MB on this phone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Close')),
        ],
      ),
    );
    if (delete != true || !mounted) return;
    final ok = await _offline.delete();
    if (mounted) {
      _toast(ok ? 'Offline map deleted' : 'Could not delete the offline map.');
    }
  }

  String _offlineLabel() {
    switch (_offline.state) {
      case OfflineState.downloading:
        final p = _offline.progress;
        return '${p.percent.toStringAsFixed(0)}% • ${p.saved} tiles';
      case OfflineState.downloaded:
        return 'Offline ${_offline.sizeMb.toStringAsFixed(1)} MB';
      case OfflineState.unavailable:
        return 'Offline unavailable';
      case OfflineState.notDownloaded:
        return 'Download map';
      case OfflineState.failed:
        return 'Retry download';
    }
  }

  Future<void> _toggleFavorite(bool isFavorite) async {
    final message = await _favorites.toggle(isFavorite);
    if (mounted) _toast(message);
  }

  void _showFavoriteError() {
    final message = _favorites.error;
    if (mounted && message != null) _toast(message);
  }

  Future<void> _getDirections() async {
    // Until the route has loaded, use the expedition's own start point.
    final head = _trail.route?.trailhead;
    final ok = await openDirections(
        head?.latitude ?? e.lat, head?.longitude ?? e.lng);
    if (!ok && mounted) _toast('Could not open Google Maps.');
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      appBar: const AppTopBar(),
      // Same shared bottom navigation. Not modified.
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (i) {
          // TODO: navigate to the other tabs the same way SettingsScreen does.
          Navigator.of(context).popUntil((r) => r.isFirst);
        },
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _hero(context),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _titleBlock(),
                        const SizedBox(height: 24),
                        _metrics(),
                        const SizedBox(height: 24),
                        _tabBar(),
                        const SizedBox(height: 24),
                        ..._tabContent(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _actionBar(),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ hero

  Widget _hero(BuildContext context) {
    return Container(
      height: 320,
      decoration: const BoxDecoration(
        color: Color(0xFFE1E3DF),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 6, offset: Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _Img(e.image),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xF2023616), Color(0x4D023616), Color(0x00023616)],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 96,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99023616), Color(0x00023616)],
                ),
              ),
            ),
          ),
          // Floating controls
          Positioned(
            left: 12,
            right: 12,
            top: 12,
            child: Row(
              children: [
                _GlassBtn(
                    icon: Icons.arrow_back,
                    size: 48,
                    onTap: () => Navigator.of(context).pop()),
                const Spacer(),
                ListenableBuilder(
                  listenable: _offline,
                  builder: (_, _) {
                    final done = _offline.state == OfflineState.downloaded;
                    final busy = _offline.state == OfflineState.downloading;
                    return Material(
                      color: const Color(0xD9FFFFFF),
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        key: const Key('offlineBadge'),
                        borderRadius: BorderRadius.circular(999),
                        onTap: _onOfflineTap,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                    color: done ? _C.accent : _C.star,
                                    shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 6),
                              Text(_offlineLabel(),
                                  style: _t(11, FontWeight.w600)),
                              const SizedBox(width: 6),
                              busy
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2))
                                  : Icon(
                                      done
                                          ? Icons.cloud_done_outlined
                                          : Icons.cloud_download_outlined,
                                      size: 15,
                                      color: _C.accent),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                _GlassBtn(
                    icon: Icons.share_outlined,
                    size: 44,
                    onTap: () => _toast('Sharing "${e.title}"…')),
                const SizedBox(width: 4),
                StreamBuilder<bool>(
                  stream: _favorites.isFavoriteStream,
                  initialData: false,
                  builder: (_, snap) {
                    final saved = snap.data ?? false;
                    return _GlassBtn(
                      icon: saved ? Icons.favorite : Icons.favorite_border,
                      size: 44,
                      onTap: () => _toggleFavorite(saved),
                    );
                  },
                ),
              ],
            ),
          ),
          // Bottom badges
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Pill(
                        color: const Color(0xE6FFFFFF),
                        child: Text(e.levelBadge,
                            style: _t(11, FontWeight.w600, spacing: 0.3)),
                      ),
                      const SizedBox(height: 6),
                      _Pill(
                        color: _C.mint,
                        child: Text(e.maxAltLabel,
                            style: _t(11, FontWeight.w700,
                                color: _C.mintText, spacing: 0.5)),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xD9FFFFFF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_camera_outlined,
                          size: 14, color: _C.accent),
                      const SizedBox(width: 4),
                      Text('1/${e.photos} Photos',
                          style: _t(11, FontWeight.w500, spacing: 0.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------- title + metrics

  Widget _titleBlock() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 14, color: _C.deep),
            const SizedBox(width: 4),
            Flexible(
              child: Text(e.region,
                  style: _t(12, FontWeight.w600,
                      color: _C.textSoft, spacing: 0.5)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(e.title,
            style: _t(26, FontWeight.w700, height: 32, spacing: -0.65)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Pill(
              color: _C.chip,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 13, color: _C.danger),
                  const SizedBox(width: 4),
                  Text('${e.rating}', style: _t(12, FontWeight.w700)),
                  const SizedBox(width: 4),
                  Text('(${e.reviewCount} reviews)',
                      style: _t(11, FontWeight.w500,
                          color: _C.textSoft, spacing: 0.5)),
                ],
              ),
            ),
            _Pill(
              color: const Color(0xFFBBEFC1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_outlined,
                      size: 13, color: Color(0xFF00210B)),
                  const SizedBox(width: 4),
                  Text(e.rankLabel,
                      style: _t(11, FontWeight.w600,
                          color: const Color(0xFF00210B), spacing: 0.5)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _metrics() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
                child: _MetricTile(
                    icon: Icons.route_outlined,
                    label: 'Distance',
                    value: e.distance,
                    sub: e.distanceSub)),
            const SizedBox(width: 12),
            Expanded(
                child: _MetricTile(
                    icon: Icons.terrain,
                    label: 'Elevation Gain',
                    value: e.gain,
                    sub: e.gainSub)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _MetricTile(
                    icon: Icons.timer_outlined,
                    label: 'Typical Pace',
                    value: e.pace,
                    sub: e.paceSub)),
            const SizedBox(width: 12),
            Expanded(
                child: _MetricTile(
                    icon: Icons.hiking,
                    label: 'Grade',
                    value: e.grade,
                    sub: e.gradeSub,
                    mint: true)),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------------ tabs

  Widget _tabBar() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final sel = i == _tab;
          return GestureDetector(
            onTap: () => setState(() => _tab = i),
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: sel ? _C.deep : _C.surface,
                borderRadius: BorderRadius.circular(999),
                boxShadow: _shadow,
              ),
              child: Row(
                children: [
                  Icon(_tabs[i].$1,
                      size: 16, color: sel ? Colors.white : _C.textSoft),
                  const SizedBox(width: 6),
                  Text(_tabs[i].$2,
                      style: _t(14, FontWeight.w600,
                          color: sel ? Colors.white : _C.textSoft,
                          spacing: 0.1)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _tabContent() {
    switch (_tab) {
      case 1:
        return _routeTab();
      case 2:
        return _reviewsTab();
      case 3:
        return _expeditionTab();
      default:
        return _overviewTab();
    }
  }

  // ---------------------------------------------------------- overview tab

  List<Widget> _overviewTab() => [
    _advisory(),
    const SizedBox(height: 24),
    if (e.profile.length >= 2) ...[
      _elevationCard(),
      const SizedBox(height: 24),
    ],
    Text('About the Expedition', style: _t(18, FontWeight.w700)),
    const SizedBox(height: 8),
    Text(e.about,
        style: _t(14, FontWeight.w400,
            color: _C.textSoft, height: 23, spacing: 0.25)),
    const SizedBox(height: 12),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final h in e.highlights)
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _C.chip,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(h.icon, size: 15, color: _C.accent),
                const SizedBox(width: 6),
                Text(h.label,
                    style: _t(12, FontWeight.w600, spacing: 0.5)),
              ],
            ),
          ),
      ],
    ),
    const SizedBox(height: 24),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text('Trek Stages & Key Waypoints',
              style: _t(16, FontWeight.w700, spacing: 0.15)),
        ),
        const SizedBox(width: 8),
        Text(e.stagesTotal,
            style: _t(11, FontWeight.w700, color: _C.deep, spacing: 0.5)),
      ],
    ),
    const SizedBox(height: 12),
    for (final s in e.stages) ...[
      _StageTile(stage: s),
      const SizedBox(height: 12),
    ],
    if (e.reviews.isNotEmpty) _ReviewCard(review: e.reviews.first),
  ];

  Widget _advisory() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.advisoryBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.only(top: 2),
            decoration: const BoxDecoration(
                color: _C.danger, shape: BoxShape.circle),
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.advisoryTitle,
                    style: _t(16, FontWeight.w700,
                        color: _C.advisoryTitle, height: 20, spacing: 0.15)),
                const SizedBox(height: 3),
                Text(e.advisoryText,
                    style: _t(14, FontWeight.w400,
                        color: _C.advisoryText, height: 19, spacing: 0.25)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _elevationCard() {
    final maxPt = e.profile.reduce((a, b) => a.altitude >= b.altitude ? a : b);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    const Icon(Icons.landscape, size: 16, color: _C.deep),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text('Elevation Topology Profile',
                          overflow: TextOverflow.ellipsis,
                          style: _t(16, FontWeight.w700, spacing: 0.15)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(e.totalLabel,
                  style: _t(11, FontWeight.w700,
                      color: _C.accent, spacing: 0.5)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _C.surfaceLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_fmt(maxPt.altitude)}m (${maxPt.name})',
                        style: _t(10, FontWeight.w400,
                            color: _C.textSoft)),
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            size: 12, color: _C.danger),
                        const SizedBox(width: 2),
                        Text('Acute Mountain Sickness Risk Zone',
                            style: _t(10, FontWeight.w600,
                                color: _C.danger)),
                      ],
                    ),
                  ],
                ),
                const Divider(height: 10, color: _C.chip),
                SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: CustomPaint(painter: _ProfilePainter(e.profile)),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final p in e.profile)
                      Flexible(
                        child: Text(p.name,
                            overflow: TextOverflow.ellipsis,
                            style: _t(9, FontWeight.w500,
                                color: _C.textSoft)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendDot(color: _C.accent, text: e.avgClimb),
              Flexible(child: _LegendDot(color: _C.danger, text: e.descent)),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ route tab

  List<Widget> _routeTab() => [
    if (e.profile.length >= 2) ...[
      _elevationCard(),
      const SizedBox(height: 24),
      Text('Waypoint Altitudes', style: _t(18, FontWeight.w700)),
      const SizedBox(height: 12),
    ],
    for (var i = 0; i < e.profile.length; i++) ...[
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _shadow,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                  color: _C.chip, shape: BoxShape.circle),
              child: Text('${i + 1}', style: _t(14, FontWeight.w700)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(e.profile[i].name,
                  style: _t(15, FontWeight.w600, spacing: 0.15)),
            ),
            Text('${_fmt(e.profile[i].altitude)} m',
                style: _t(14, FontWeight.w700, color: _C.accent)),
          ],
        ),
      ),
      const SizedBox(height: 10),
    ],
    const SizedBox(height: 14),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Trek Stages', style: _t(16, FontWeight.w700)),
        Text(e.stagesTotal,
            style: _t(11, FontWeight.w700, color: _C.deep)),
      ],
    ),
    const SizedBox(height: 12),
    for (final s in e.stages) ...[
      _StageTile(stage: s),
      const SizedBox(height: 12),
    ],
  ];

  // ---------------------------------------------------------- reviews tab

  List<Widget> _reviewsTab() => [
    Row(
      children: [
        const Icon(Icons.star, color: _C.star, size: 22),
        const SizedBox(width: 6),
        Text('${e.rating}', style: _t(22, FontWeight.w700)),
        const SizedBox(width: 8),
        Text('${e.reviewCount} reviews',
            style: _t(13, FontWeight.w500, color: _C.textSoft)),
      ],
    ),
    const SizedBox(height: 16),
    if (e.reviews.isEmpty)
      Text('No written reviews yet. Be the first after your hike.',
          style: _t(14, FontWeight.w500, color: _C.textSoft)),
    for (final r in e.reviews) ...[
      _ReviewCard(review: r),
      const SizedBox(height: 12),
    ],
  ];

  // ------------------------------------------------------ expedition tab

  List<Widget> _expeditionTab() => [
    _InfoCard(
        icon: Icons.wb_sunny_outlined,
        title: 'Best Season',
        items: e.bestSeason),
    const SizedBox(height: 16),
    _InfoCard(
        icon: Icons.badge_outlined,
        title: 'Permits & Costs',
        items: e.permits),
    const SizedBox(height: 16),
    _packingCard(),
    const SizedBox(height: 16),
    _InfoCard(
        icon: Icons.health_and_safety_outlined,
        title: e.safetyTitle,
        items: e.acclimatization,
        accent: _C.danger),
    const SizedBox(height: 16),
    _InfoCard(
        icon: Icons.lightbulb_outline,
        title: 'Pro Tips',
        items: e.proTips),
  ];

  Widget _packingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.backpack_outlined,
                      size: 18, color: _C.deep),
                  const SizedBox(width: 8),
                  Text('Packing Checklist',
                      style: _t(16, FontWeight.w700, spacing: 0.15)),
                ],
              ),
              Text('${_packed.length}/${e.packing.length}',
                  style: _t(11, FontWeight.w700, color: _C.accent)),
            ],
          ),
          const SizedBox(height: 4),
          for (final item in e.packing)
            InkWell(
              onTap: () => setState(() {
                _packed.contains(item)
                    ? _packed.remove(item)
                    : _packed.add(item);
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      _packed.contains(item)
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      size: 20,
                      color: _packed.contains(item) ? _C.accent : _C.textSoft,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(item,
                          style: _t(13, FontWeight.w500,
                              color: _packed.contains(item)
                                  ? _C.textSoft
                                  : _C.text,
                              height: 18)
                              .copyWith(
                              decoration: _packed.contains(item)
                                  ? TextDecoration.lineThrough
                                  : null)),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- action bar

  Widget _actionBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xF2F8FAF6),
        boxShadow: [
          BoxShadow(
              color: Color(0x14191C1A), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) =>
                        ExpeditionMapScreen(expedition: widget.expedition))),
                icon: const Icon(Icons.explore_outlined, size: 18),
                label: Text('Map',
                    style: _t(14, FontWeight.w700,
                        color: _C.deep, spacing: 0.1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: _C.deep,
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 52,
              width: 52,
              child: Tooltip(
                message: 'Get directions',
                child: ElevatedButton(
                  key: const Key('getDirectionsButton'),
                  onPressed: _getDirections,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _C.deep,
                    elevation: 0.5,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Icon(Icons.directions, size: 22),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _openPlanner,
                  icon: const Icon(Icons.event_note_outlined, size: 18),
                  label: Text('Plan Expedition',
                      style: _t(14, FontWeight.w700,
                          color: Colors.white, spacing: 0.1)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.primary,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------------------- planner

  /// Plan Expedition: pick a start date, group size and guide, then confirm.
  /// Kept in memory only. Hook it to your database/ViewModel to save plans.
  void _openPlanner() {
    DateTime? date;
    int people = 1;
    bool guide = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _C.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Plan Expedition', style: _t(20, FontWeight.w700)),
              const SizedBox(height: 4),
              Text(e.title,
                  style: _t(13, FontWeight.w500, color: _C.textSoft)),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event, color: _C.accent),
                title: Text(
                    date == null
                        ? 'Choose start date'
                        : '${date!.day}/${date!.month}/${date!.year}',
                    style: _t(14, FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate: now.add(const Duration(days: 7)),
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 730)),
                  );
                  if (picked != null) setS(() => date = picked);
                },
              ),
              Row(
                children: [
                  const Icon(Icons.groups_outlined, color: _C.accent),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Text('Group size', style: _t(14, FontWeight.w600))),
                  IconButton(
                    onPressed:
                    people > 1 ? () => setS(() => people--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$people', style: _t(15, FontWeight.w700)),
                  IconButton(
                    onPressed:
                    people < 20 ? () => setS(() => people++) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.hiking, color: _C.accent),
                title: Text('Hire a local guide',
                    style: _t(14, FontWeight.w600)),
                value: guide,
                activeColor: _C.primary,
                onChanged: (v) => setS(() => guide = v),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _C.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: date == null
                      ? null
                      : () {
                    Navigator.pop(ctx);
                    _toast(
                        'Plan saved: ${e.title} • ${date!.day}/${date!.month}/${date!.year} • $people ${people == 1 ? 'person' : 'people'}${guide ? ' • with guide' : ''}');
                  },
                  child: Text('Confirm Plan',
                      style: _t(14, FontWeight.w700, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmt(int n) {
    final s = n.toString();
    return s.length > 3 ? '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}' : s;
  }
}

// ===========================================================================
// Small widgets
// ===========================================================================

class _Img extends StatelessWidget {
  final String path;
  const _Img(this.path);

  Widget _fallback() => Container(
    color: _C.accent.withOpacity(0.35),
    child: const Icon(Icons.landscape, color: Colors.white70, size: 48),
  );

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('http')) {
      return Image.network(path,
          fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
    }
    return Image.asset(path,
        fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback());
  }
}

class _GlassBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  const _GlassBtn({required this.icon, required this.size, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xCCFFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: 20, color: _C.text),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final Color color;
  final Widget child;
  const _Pill({required this.color, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration:
    BoxDecoration(color: color, borderRadius: BorderRadius.circular(999)),
    child: child,
  );
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label, value, sub;
  final bool mint;
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.sub,
    this.mint = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: mint ? _C.mint : _C.surfaceLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: mint ? _C.mintText : _C.deep),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(11, FontWeight.w500,
                        color: _C.textSoft, spacing: 0.3)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(16, FontWeight.w700, spacing: 0.15)),
                Text(sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(10, mint ? FontWeight.w600 : FontWeight.w400,
                        color: mint ? _C.mintText : const Color(0xCC414941))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 4),
      Flexible(
        child: Text(text,
            overflow: TextOverflow.ellipsis,
            style: _t(11, FontWeight.w500,
                color: _C.textSoft, spacing: 0.3)),
      ),
    ],
  );
}

/// Tappable stage card. Tap to expand and read the stage notes.
class _StageTile extends StatefulWidget {
  final ExpeditionStage stage;
  const _StageTile({required this.stage});

  @override
  State<_StageTile> createState() => _StageTileState();
}

class _StageTileState extends State<_StageTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.stage;
    final dark = s.crux;
    return Material(
      color: dark ? _C.primary : _C.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 0.5,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _open = !_open),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dark ? _C.mint : _C.chip,
                      shape: BoxShape.circle,
                    ),
                    child: Text(s.number,
                        style: _t(14, FontWeight.w700,
                            color: dark ? _C.mintText : _C.text)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(s.title,
                                  style: _t(15, FontWeight.w700,
                                      color: dark ? Colors.white : _C.text,
                                      height: 22,
                                      spacing: 0.15)),
                            ),
                            if (dark) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _C.danger,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('THE\nCRUX',
                                    style: _t(8, FontWeight.w700,
                                        color: Colors.white, height: 10)),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(s.detail,
                            style: _t(11, FontWeight.w500,
                                color: dark
                                    ? const Color(0xFF8BBD92)
                                    : _C.textSoft,
                                spacing: 0.4)),
                      ],
                    ),
                  ),
                  Icon(_open ? Icons.expand_less : Icons.chevron_right,
                      size: 20, color: dark ? Colors.white : _C.textSoft),
                ],
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox(width: double.infinity),
                secondChild: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 48),
                  child: Text(s.note,
                      style: _t(13, FontWeight.w400,
                          color: dark ? Colors.white70 : _C.textSoft,
                          height: 19)),
                ),
                crossFadeState: _open
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ExpeditionReview review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final r = review;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _C.chip,
                child: Text(r.name[0], style: _t(16, FontWeight.w700)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(r.name,
                              style: _t(16, FontWeight.w700, spacing: 0.15)),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified_outlined,
                            size: 15, color: _C.accent),
                      ],
                    ),
                    Text('${r.role} • ${r.date}',
                        style: _t(11, FontWeight.w500,
                            color: _C.textSoft, spacing: 0.4)),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(
                      r.rating >= i
                          ? Icons.star
                          : (r.rating >= i - 0.5
                          ? Icons.star_half
                          : Icons.star_border),
                      size: 13,
                      color: _C.danger,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('“${r.text}”',
              style: _t(14, FontWeight.w400, height: 23, spacing: 0.25)),
          const SizedBox(height: 12),
          const Divider(height: 1, color: _C.chip),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.thumb_up_alt_outlined,
                      size: 14, color: _C.textSoft),
                  const SizedBox(width: 4),
                  Text('Helpful (${r.helpful})',
                      style: _t(11, FontWeight.w500, color: _C.textSoft)),
                ],
              ),
              Text('Read all reviews →',
                  style: _t(11, FontWeight.w700, color: _C.deep)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> items;
  final Color accent;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.items,
    this.accent = _C.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: _shadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(title, style: _t(16, FontWeight.w700, spacing: 0.15)),
            ],
          ),
          const SizedBox(height: 10),
          for (final it in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(top: 7),
                    decoration:
                    BoxDecoration(color: accent, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(it,
                        style: _t(13, FontWeight.w400,
                            color: _C.textSoft, height: 19, spacing: 0.2)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Elevation chart
// ===========================================================================

class _ProfilePainter extends CustomPainter {
  final List<ExpeditionWaypoint> pts;
  _ProfilePainter(this.pts);

  @override
  void paint(Canvas canvas, Size size) {
    if (pts.length < 2) return;
    final alts = pts.map((p) => p.altitude.toDouble()).toList();
    final minA = alts.reduce(math.min);
    final maxA = alts.reduce(math.max);
    const padX = 8.0, padT = 18.0, padB = 6.0;
    final w = size.width - padX * 2;
    final h = size.height - padT - padB;

    Offset at(int i) => Offset(
      padX + w * i / (pts.length - 1),
      padT + h * (1 - (alts[i] - minA) / (maxA - minA)),
    );

    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < pts.length; i++) {
      final a = at(i - 1), b = at(i);
      final mx = a.dx + (b.dx - a.dx) / 2;
      line.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }

    final fill = Path.from(line)
      ..lineTo(at(pts.length - 1).dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x731E4D2B), Color(0x051E4D2B)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = _C.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    final maxIdx = alts.indexOf(maxA);
    for (var i = 0; i < pts.length; i++) {
      final isMax = i == maxIdx;
      canvas.drawCircle(at(i), isMax ? 5 : 4,
          Paint()..color = isMax ? const Color(0xFFBA1A1A) : _C.accent);
      canvas.drawCircle(
          at(i),
          isMax ? 5 : 4,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);
    }

    // Label on the highest point
    final tp = TextPainter(
      text: TextSpan(
        text: '${pts[maxIdx].altitude}m',
        style: const TextStyle(
            color: Color(0xFFBA1A1A), fontSize: 9, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final p = at(maxIdx);
    final dx = (p.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
    tp.paint(canvas, Offset(dx, math.max(0, p.dy - 16)));
  }

  @override
  bool shouldRepaint(covariant _ProfilePainter old) => old.pts != pts;
}