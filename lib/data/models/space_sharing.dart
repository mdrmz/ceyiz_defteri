/// A person who works on a space.
class SpaceMember {
  const SpaceMember({
    required this.userId,
    required this.displayName,
    required this.isOwner,
  });

  final String userId;
  final String? displayName;
  final bool isOwner;

  @override
  bool operator ==(Object other) =>
      other is SpaceMember &&
      other.userId == userId &&
      other.displayName == displayName &&
      other.isOwner == isOwner;

  @override
  int get hashCode => Object.hash(userId, displayName, isOwner);
}

/// Whether a space is shared, who owns it and who works on it.
class SpaceSharing {
  const SpaceSharing({
    required this.spaceId,
    required this.isShared,
    required this.ownerId,
    required this.members,
  });

  final String spaceId;
  final bool isShared;
  final String ownerId;

  /// Owner first, then the others by the time they joined.
  final List<SpaceMember> members;

  @override
  bool operator ==(Object other) =>
      other is SpaceSharing &&
      other.spaceId == spaceId &&
      other.isShared == isShared &&
      other.ownerId == ownerId &&
      _listEquals(other.members, members);

  @override
  int get hashCode =>
      Object.hash(spaceId, isShared, ownerId, Object.hashAll(members));
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// A code another person types to join a space.
class Invite {
  const Invite({
    required this.code,
    required this.spaceId,
    required this.expiresAt,
  });

  /// Six characters from [InviteCode.alphabet], without the dash.
  final String code;
  final String spaceId;
  final DateTime expiresAt;
}

/// Why sharing could not be done.
enum SharingError {
  /// Firebase is not set up in this build.
  unavailable,
  notSignedIn,
  invalidCode,
  expiredCode,

  /// The device is offline or the server did not answer.
  network,

  /// The owner of a space cannot leave it.
  ownerCannotLeave,
}

class SharingException implements Exception {
  const SharingException(this.error);

  final SharingError error;

  @override
  String toString() => 'SharingException($error)';
}
