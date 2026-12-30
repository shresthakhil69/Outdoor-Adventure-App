import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/history_view_model.dart';
import '../widgets/history_tile.dart';

/// "My activities": past hikes and rides, newest first.
class RouteHistoryScreen extends StatefulWidget {
  /// Overridable so tests can run without Firebase.
  final String? Function()? currentUserId;
  const RouteHistoryScreen({super.key, this.currentUserId});

  @override
  State<RouteHistoryScreen> createState() => _RouteHistoryScreenState();
}

class _RouteHistoryScreenState extends State<RouteHistoryScreen> {
  bool _loadStarted = false;
  bool _loggedOut = false;

  @override
  void initState() {
    super.initState();
    // Runs once, after the first frame, so it is safe to use context.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    final uid = widget.currentUserId != null
        ? widget.currentUserId!()
        : FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      setState(() => _loggedOut = true);
      return;
    }
    setState(() => _loadStarted = true);
    context.read<HistoryViewModel>().load(uid);
  }

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
        title: Text('My Activities', style: AppTextStyles.pageTitle),
      ),
      body: _body(history),
    );
  }

  Widget _body(HistoryViewModel history) {
    if (_loggedOut) {
      return _message(
        icon: Icons.lock_outline,
        text: 'Please log in to see your activities.',
      );
    }
    if (!_loadStarted || history.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (history.error != null) {
      return _message(
        icon: Icons.error_outline,
        text: history.error!,
        action: TextButton(onPressed: _load, child: const Text('Try again')),
      );
    }
    if (history.activities.isEmpty) {
      return _message(
        illustration: const _EmptyIllustration(),
        text: 'No activities yet',
        detail: 'Your hikes and rides will show up here. '
            'Get out there and record your first adventure!',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: history.activities.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        final record = history.activities[i];
        return HistoryTile(
          record: record,
          onTap: () =>
              Navigator.pushNamed(context, '/summary', arguments: record),
        );
      },
    );
  }

  Widget _message({
    IconData? icon,
    Widget? illustration,
    required String text,
    String? detail,
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            illustration ?? Icon(icon, size: 48, color: AppColors.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: AppTextStyles.body),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail,
                  textAlign: TextAlign.center, style: AppTextStyles.caption),
            ],
            if (action != null) ...[const SizedBox(height: 8), action],
          ],
        ),
      ),
    );
  }
}

/// A hiker and a bike in a soft circle.
class _EmptyIllustration extends StatelessWidget {
  const _EmptyIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(
        color: AppColors.mint,
        shape: BoxShape.circle,
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.hiking, size: 48, color: AppColors.primary),
          Icon(Icons.directions_bike, size: 40, color: AppColors.primary),
        ],
      ),
    );
  }
}
