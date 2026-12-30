import '../model/invite_model.dart';

/// US35: invitations to a trip.
abstract class InviteRepo {
  /// Saves the invite. Looks the person up first; if they are on the app
  /// the invite is addressed to them so they can accept or decline.
  /// Inviting someone who declined before replaces the old invite.
  Future<void> sendInvite(InviteModel invite);

  /// What the organizer sees for one trip.
  Future<List<InviteModel>> getInvitesForTrip(String ownerId, String tripId);

  /// Invitations addressed to [uid] that are still waiting for an answer.
  Future<List<InviteModel>> getPendingInvitesForUser(String uid);

  /// The invited person answers. Only they are allowed to do this.
  Future<void> respond(InviteModel invite, {required bool accept});

  /// The organizer takes an invite back.
  Future<void> removeInvite(InviteModel invite);
}
