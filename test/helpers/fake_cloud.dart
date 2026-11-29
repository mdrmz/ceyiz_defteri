import 'dart:async';

import 'package:ceyiz_defteri/data/models/app_user.dart';
import 'package:ceyiz_defteri/data/repository/auth_repository.dart';
import 'package:ceyiz_defteri/data/sync/remote_store.dart';

/// A cloud shared by every fake phone in a test. Enforces membership the
/// way `firestore.rules` does, so tests catch writes the server would
/// refuse.
class FakeCloud implements RemoteStore {
  final spaces = <String, RemoteSpace>{};
  final invites = <String, RemoteInvite>{};
  final docs = <String, Map<String, Map<String, Object?>>>{};
  final _controllers = <String, StreamController<List<RemoteDoc>>>{};

  /// When true every call fails as if the device were offline.
  bool offline = false;

  /// The user the next calls are made as. [FakeCloudClient] sets it.
  String? actingAs;

  void _check() {
    if (offline) throw const RemoteUnavailableException('offline');
  }

  void _mustBeMember(String spaceId) {
    final space = spaces[spaceId];
    if (space == null || !space.memberIds.contains(actingAs)) {
      throw StateError('permission-denied: $actingAs on $spaceId');
    }
  }

  String _key(String spaceId, String collection) => '$spaceId/$collection';

  @override
  Future<void> createSpace(RemoteSpace space) async {
    _check();
    spaces[space.id] = space;
  }

  @override
  Future<RemoteSpace?> readSpace(String spaceId) async {
    _check();
    final space = spaces[spaceId];
    if (space == null || !space.memberIds.contains(actingAs)) return null;
    return space;
  }

  @override
  Future<void> saveInvite(RemoteInvite invite) async {
    _check();
    _mustBeMember(invite.spaceId);
    invites[invite.code] = invite;
  }

  @override
  Future<RemoteInvite?> readInvite(String code) async {
    _check();
    return invites[code];
  }

  @override
  Future<void> joinSpace({
    required String spaceId,
    required String userId,
    required String inviteCode,
  }) async {
    _check();
    final invite = invites[inviteCode];
    if (invite == null || invite.spaceId != spaceId) {
      throw StateError('permission-denied: bad invite');
    }
    final space = spaces[spaceId]!;
    spaces[spaceId] = RemoteSpace(
      id: space.id,
      name: space.name,
      ownerId: space.ownerId,
      memberIds: {...space.memberIds, userId}.toList(),
    );
  }

  @override
  Future<void> leaveSpace({
    required String spaceId,
    required String userId,
  }) async {
    _check();
    final space = spaces[spaceId]!;
    spaces[spaceId] = RemoteSpace(
      id: space.id,
      name: space.name,
      ownerId: space.ownerId,
      memberIds: [...space.memberIds]..remove(userId),
    );
  }

  @override
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> list,
  ) async {
    _check();
    _mustBeMember(spaceId);
    final key = _key(spaceId, collection);
    final stored = docs.putIfAbsent(key, () => {});
    for (final doc in list) {
      stored[doc.id] = {...doc.data};
    }
    _controllers[key]?.add([
      for (final doc in list) (id: doc.id, data: {...doc.data}),
    ]);
  }

  @override
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection) {
    final key = _key(spaceId, collection);
    final controller = _controllers.putIfAbsent(
      key,
      () => StreamController<List<RemoteDoc>>.broadcast(sync: false),
    );
    return Stream.multi((listener) {
      final current = docs[key] ?? const {};
      listener.add([
        for (final e in current.entries) (id: e.key, data: {...e.value}),
      ]);
      final sub = controller.stream.listen(
        listener.add,
        onError: listener.addError,
      );
      listener.onCancel = sub.cancel;
    });
  }
}

/// One phone's view of [FakeCloud]: every call is made as [userId].
class FakeCloudClient implements RemoteStore {
  FakeCloudClient(this.cloud, this.userId);

  final FakeCloud cloud;
  String? userId;

  T _as<T>(T Function() call) {
    cloud.actingAs = userId;
    return call();
  }

  @override
  Future<void> createSpace(RemoteSpace space) =>
      _as(() => cloud.createSpace(space));

  @override
  Future<RemoteSpace?> readSpace(String spaceId) =>
      _as(() => cloud.readSpace(spaceId));

  @override
  Future<void> saveInvite(RemoteInvite invite) =>
      _as(() => cloud.saveInvite(invite));

  @override
  Future<RemoteInvite?> readInvite(String code) =>
      _as(() => cloud.readInvite(code));

  @override
  Future<void> joinSpace({
    required String spaceId,
    required String userId,
    required String inviteCode,
  }) => _as(
    () => cloud.joinSpace(
      spaceId: spaceId,
      userId: userId,
      inviteCode: inviteCode,
    ),
  );

  @override
  Future<void> leaveSpace({required String spaceId, required String userId}) =>
      _as(() => cloud.leaveSpace(spaceId: spaceId, userId: userId));

  @override
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> docs,
  ) => _as(() => cloud.upsertDocs(spaceId, collection, docs));

  @override
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection) =>
      cloud.watchDocs(spaceId, collection);
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this._user, this.nextUser});

  AppUser? _user;

  /// Who signs in when [signInWithGoogle] is called; null means the
  /// person closed the account picker.
  AppUser? nextUser;

  final _changes = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _user;

  @override
  Stream<AppUser?> watchUser() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    if (nextUser != null) {
      _user = nextUser;
      _changes.add(_user);
    }
    return nextUser;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }
}
