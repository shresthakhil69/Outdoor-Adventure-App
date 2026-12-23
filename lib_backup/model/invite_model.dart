enum InviteMethod { username, phone }

enum InviteStatus { pending, accepted, declined }

/// One invitation sent by the trip organizer (US35).
/// Kept in memory for now. The database phase will store it in Firestore.
class InviteModel {
  final String id; // normalized username or phone, used to spot duplicates
  final String contact; // text shown in the list, e.g. "@sita_g"
  final InviteMethod method;
  final InviteStatus status;
  final DateTime invitedAt;

  const InviteModel({
    required this.id,
    required this.contact,
    required this.method,
    required this.invitedAt,
    this.status = InviteStatus.pending,
  });

  InviteModel copyWith({InviteStatus? status}) => InviteModel(
        id: id,
        contact: contact,
        method: method,
        invitedAt: invitedAt,
        status: status ?? this.status,
      );
}
