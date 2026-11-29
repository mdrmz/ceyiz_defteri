/// A document in the cloud: its id and its fields. Times are stored as
/// milliseconds since epoch so every backend can hold them.
typedef RemoteDoc = ({String id, Map<String, Object?> data});

/// A shared space as stored in the cloud.
class RemoteSpace {
  const RemoteSpace({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.memberIds,
  });

  final String id;
  final String name;
  final String ownerId;
  final List<String> memberIds;
}

class RemoteInvite {
  const RemoteInvite({
    required this.code,
    required this.spaceId,
    required this.createdBy,
    required this.expiresAt,
  });

  final String code;
  final String spaceId;
  final String createdBy;
  final DateTime expiresAt;
}

/// Thrown when the server cannot be reached in time.
class RemoteUnavailableException implements Exception {
  const RemoteUnavailableException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'RemoteUnavailableException($cause)';
}

/// The cloud side of sharing. Only the sync layer and the sharing
/// repository use it; Firestore is one implementation, tests use another.
abstract interface class RemoteStore {
  /// Creates [space]; completes once the server has it.
  Future<void> createSpace(RemoteSpace space);

  /// The space, or null when it is missing or the user may not read it.
  Future<RemoteSpace?> readSpace(String spaceId);

  Future<void> saveInvite(RemoteInvite invite);

  /// The invite with [code], or null when there is none.
  Future<RemoteInvite?> readInvite(String code);

  /// Adds [userId] to the members of [spaceId] using [inviteCode].
  Future<void> joinSpace({
    required String spaceId,
    required String userId,
    required String inviteCode,
  });

  /// Removes [userId] from the members of [spaceId].
  Future<void> leaveSpace({required String spaceId, required String userId});

  /// Writes [docs] into [collection] of [spaceId]. Completes once the writes
  /// are queued; they reach the server when the device is online.
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> docs,
  );

  /// Emits all documents of [collection] first, then the changed ones.
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection);
}

/// Used when Firebase is not set up in this build.
class UnavailableRemoteStore implements RemoteStore {
  const UnavailableRemoteStore();

  Never _fail() => throw const RemoteUnavailableException('not configured');

  @override
  Future<void> createSpace(RemoteSpace space) async => _fail();

  @override
  Future<RemoteSpace?> readSpace(String spaceId) async => _fail();

  @override
  Future<void> saveInvite(RemoteInvite invite) async => _fail();

  @override
  Future<RemoteInvite?> readInvite(String code) async => _fail();

  @override
  Future<void> joinSpace({
    required String spaceId,
    required String userId,
    required String inviteCode,
  }) async => _fail();

  @override
  Future<void> leaveSpace({
    required String spaceId,
    required String userId,
  }) async => _fail();

  @override
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> docs,
  ) async => _fail();

  @override
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection) =>
      const Stream.empty();
}
