import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../model/invite_model.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../viewmodel/trip_view_model.dart';
import 'pill_badge.dart';
import 'planning_card.dart';

/// US35: invite friends by username or phone number and see who accepted.
/// Pass the trip id, or [TripViewModel.draftTripId] before the trip exists.
class InviteFriendsCard extends StatefulWidget {
  const InviteFriendsCard({super.key, required this.tripId});

  final String tripId;

  @override
  State<InviteFriendsCard> createState() => _InviteFriendsCardState();
}

class _InviteFriendsCardState extends State<InviteFriendsCard> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final error = context
        .read<TripViewModel>()
        .inviteFriend(widget.tripId, _controller.text);
    setState(() => _error = error);
    if (error == null) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<TripViewModel>();
    final invites = trip.invitesFor(widget.tripId);
    final accepted = trip.acceptedCount(widget.tripId);
    final pending = trip.pendingCount(widget.tripId);

    return PlanningCard(
      icon: Icons.group_add_outlined,
      title: 'Invite friends',
      trailing: PillBadge(
        text: '${trip.activeInviteCount(widget.tripId)}/${TripViewModel.maxParticipants}',
        background: AppColors.surfaceContainer,
        textColor: AppColors.onSurfaceVariant,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: 'Username or phone number',
              errorText: _error,
              filled: true,
              fillColor: AppColors.cardTint,
              prefixIcon: const Icon(Icons.person_search_outlined),
              suffixIcon: IconButton(
                tooltip: 'Send invite',
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                onPressed: _send,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (invites.isEmpty)
            Text(
              'No one invited yet. Invite by username or a phone number '
              '(Nepal numbers or +country code).',
              style: AppTextStyles.body14,
            )
          else ...[
            Text(
              '$accepted accepted  â€¢  $pending pending',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 4),
            for (final invite in invites)
              _InviteRow(tripId: widget.tripId, invite: invite),
          ],
        ],
      ),
    );
  }
}

class _InviteRow extends StatelessWidget {
  const _InviteRow({required this.tripId, required this.invite});

  final String tripId;
  final InviteModel invite;

  @override
  Widget build(BuildContext context) {
    final trip = context.read<TripViewModel>();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceContainer,
            child: Icon(
              invite.method == InviteMethod.phone
                  ? Icons.phone_outlined
                  : Icons.alternate_email,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              invite.contact,
              style: AppTextStyles.linkTitle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          _StatusPill(invite.status),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (value) {
              switch (value) {
                case 'accept':
                  trip.respondToInvite(tripId, invite.id, accept: true);
                case 'decline':
                  trip.respondToInvite(tripId, invite.id, accept: false);
                case 'remove':
                  trip.removeInvite(tripId, invite.id);
              }
            },
            itemBuilder: (_) => [
              // The invited person does this on their own phone later.
              // Shown only in debug builds so you can test the three states.
              if (kDebugMode) ...const [
                PopupMenuItem(value: 'accept', child: Text('Demo: mark accepted')),
                PopupMenuItem(value: 'decline', child: Text('Demo: mark declined')),
              ],
              const PopupMenuItem(value: 'remove', child: Text('Remove')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);

  final InviteStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      InviteStatus.accepted => ('Accepted', AppColors.mint, AppColors.accentText),
      InviteStatus.declined => ('Declined', AppColors.errorContainer, AppColors.error),
      InviteStatus.pending => ('Pending', AppColors.surfaceContainer, AppColors.onSurfaceVariant),
    };
    return PillBadge(text: label, background: bg, textColor: fg);
  }
}
