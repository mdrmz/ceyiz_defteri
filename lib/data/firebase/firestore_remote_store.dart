import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../sync/remote_store.dart';

/// [RemoteStore] on Cloud Firestore.
///
/// Layout (see `firestore.rules`):
/// - `spaces/{spaceId}`: name, ownerId, memberIds, joinCode
/// - `spaces/{spaceId}/{collection}/{docId}`: synced rows
/// - `invites/{code}`: spaceId, createdBy, expiresAt
class FirestoreRemoteStore implements RemoteStore {
  FirestoreRemoteStore(this._firestore);

  final FirebaseFirestore _firestore;

  /// How long to wait for the server on steps that need it, such as
  /// joining with a code.
  static const _serverTimeout = Duration(seconds: 15);

  DocumentReference<Map<String, Object?>> _space(String id) =>
      _firestore.collection('spaces').doc(id);

  DocumentReference<Map<String, Object?>> _invite(String code) =>
      _firestore.collection('invites').doc(code);

  Future<T> _server<T>(Future<T> future) async {
    try {
      return await future.timeout(_serverTimeout);
    } on TimeoutException catch (e) {
      throw RemoteUnavailableException(e);
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable' || e.code == 'deadline-exceeded') {
        throw RemoteUnavailableException(e);
      }
      rethrow;
    }
  }

  @override
  Future<void> createSpace(RemoteSpace space) => _server(
    _space(space.id).set({
      'name': space.name,
      'ownerId': space.ownerId,
      'memberIds': space.memberIds,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    }),
  );

  @override
  Future<RemoteSpace?> readSpace(String spaceId) async {
    try {
      final snap = await _server(
        _space(spaceId).get(const GetOptions(source: Source.server)),
      );
      final data = snap.data();
      if (data == null) return null;
      return RemoteSpace(
        id: spaceId,
        name: data['name'] as String? ?? '',
        ownerId: data['ownerId'] as String? ?? '',
        memberIds: [
          for (final id in data['memberIds'] as List? ?? const []) '$id',
        ],
      );
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<void> saveInvite(RemoteInvite invite) => _server(
    _invite(invite.code).set({
      'spaceId': invite.spaceId,
      'createdBy': invite.createdBy,
      'expiresAt': invite.expiresAt.millisecondsSinceEpoch,
    }),
  );

  @override
  Future<RemoteInvite?> readInvite(String code) async {
    final snap = await _server(
      _invite(code).get(const GetOptions(source: Source.server)),
    );
    final data = snap.data();
    if (data == null) return null;
    return RemoteInvite(
      code: code,
      spaceId: data['spaceId'] as String? ?? '',
      createdBy: data['createdBy'] as String? ?? '',
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (data['expiresAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  @override
  Future<void> joinSpace({
    required String spaceId,
    required String userId,
    required String inviteCode,
  }) => _server(
    _space(spaceId).update({
      'memberIds': FieldValue.arrayUnion([userId]),
      'joinCode': inviteCode,
    }),
  );

  @override
  Future<void> leaveSpace({required String spaceId, required String userId}) =>
      _server(
        _space(spaceId).update({
          'memberIds': FieldValue.arrayRemove([userId]),
        }),
      );

  @override
  Future<void> upsertDocs(
    String spaceId,
    String collection,
    List<RemoteDoc> docs,
  ) async {
    final target = _space(spaceId).collection(collection);
    // A batch holds at most 500 writes.
    for (var start = 0; start < docs.length; start += 400) {
      final batch = _firestore.batch();
      for (final doc in docs.skip(start).take(400)) {
        batch.set(target.doc(doc.id), doc.data);
      }
      // Not awaited: Firestore keeps the writes on the device and sends
      // them when it is online. Awaiting would wait for the server.
      unawaited(
        batch.commit().catchError(
          (Object e) => debugPrint('sync: write $collection: $e'),
        ),
      );
    }
  }

  @override
  Stream<List<RemoteDoc>> watchDocs(String spaceId, String collection) {
    return _space(spaceId)
        .collection(collection)
        .snapshots()
        .map(
          (snap) => [
            for (final change in snap.docChanges)
              if (change.type != DocumentChangeType.removed)
                if (change.doc.data() case final data?)
                  (id: change.doc.id, data: data),
          ],
        );
  }
}
