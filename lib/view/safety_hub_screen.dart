import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/share_view_model.dart';

/// S13 Safety hub: US51 live location, and stopping US52 route links.
class SafetyHubScreen extends StatelessWidget {
  const SafetyHubScreen({super.key});

  void _send(String id, String intro) => SharePlus.instance
      .share(ShareParams(text: '$intro\n${shareLink(id)}'));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShareViewModel>();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final live = vm.isLive;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Safety hub')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: live ? Colors.red.shade700 : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              live
                  ? 'Live location sharing is ON'
                  : 'Live location sharing is off',
              style: AppTextStyles.cardTitle
                  .copyWith(color: live ? Colors.white : AppColors.textDark),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: AppColors.primary,
            ),
            onPressed: vm.busy
                ? null
                : () async {
                    if (live) return vm.stop(vm.liveId!);
                    await vm.start();
                    if (vm.liveId != null) {
                      _send(vm.liveId!, 'Follow my live location:');
                    }
                  },
            child: Text(vm.busy
                ? 'Starting…'
                : live
                    ? 'Stop sharing'
                    : 'Start sharing'),
          ),
          if (vm.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(vm.error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 24),
          Text('Active links', style: AppTextStyles.cardTitle),
          if (uid == null)
            const Text('Log in to see your links.')
          else
            StreamBuilder(
              stream: vm.repo.active(uid),
              builder: (context, snap) {
                if (snap.hasError) return const Text('Could not load links.');
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) return const Text('Nothing is being shared.');
                return Column(
                  children: [
                    for (final d in docs)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(d['type'] == 'live'
                            ? 'Live location'
                            : 'Route: ${d['tripName']}'),
                        leading: IconButton(
                          tooltip: 'Send link again',
                          icon: const Icon(Icons.share_outlined),
                          onPressed: () => _send(d.id, 'Here is my link:'),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Copy link',
                              icon: const Icon(Icons.copy),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: shareLink(d.id)));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Link copied')),
                                );
                              },
                            ),
                            TextButton(
                              onPressed: () => vm.stop(d.id),
                              child: const Text('Stop'),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
