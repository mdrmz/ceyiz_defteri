import '../models/space_sharing.dart';

/// Shares a space with a partner or family through invite codes. Every
/// method throws [SharingException] when it cannot do its job.
abstract interface class SharingRepository {
  /// Whether this build can share at all (Firebase is set up).
  bool get isAvailable;

  /// How long an invite code can be used.
  static const inviteLifetime = Duration(days: 7);

  /// Creates a new invite code for [spaceId]. A space that is not shared yet
  /// is first copied to the cloud with the signed-in user as its owner.
  Future<Invite> createInvite(String spaceId);

  /// Joins the space of the invite [code] and selects it. Returns its id.
  Future<String> joinWithCode(String code);

  /// Leaves [spaceId] and goes back to the home space. The owner cannot
  /// leave.
  Future<void> leaveSpace(String spaceId);
}
