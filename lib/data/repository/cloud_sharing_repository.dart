import 'package:drift/drift.dart';

import '../../core/utils/invite_code.dart';
import '../drift/app_database.dart' as db;
import '../models/app_user.dart';
import '../models/space_sharing.dart';
import '../sync/remote_store.dart';
import '../sync/sync_engine.dart';
import 'auth_repository.dart';
import 'sharing_repository.dart';
import 'space_repository.dart';

class CloudSharingRepository implements SharingRepository {
  CloudSharingRepository({
    required db.AppDatabase database,
    required this._remote,
    required this._auth,
    required this._spaces,
    required this.isAvailable,
    DateTime Function()? clock,
    String Function()? newCode,
  }) : _db = database,
       _clock = clock ?? DateTime.now,
       _newCode = newCode ?? InviteCode.generate;

  final db.AppDatabase _db;
  final RemoteStore _remote;
  final AuthRepository _auth;
  final SpaceRepository _spaces;
  final DateTime Function() _clock;
  final String Function() _newCode;

  @override
  final bool isAvailable;

  AppUser _user() {
    if (!isAvailable) throw const SharingException(SharingError.unavailable);
    return _auth.currentUser ??
        (throw const SharingException(SharingError.notSignedIn));
  }

  Future<T> _online<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on RemoteUnavailableException {
      throw const SharingException(SharingError.network);
    }
  }

  Future<void> _saveSelf(String spaceId, AppUser user) async {
    final now = _clock();
    await _db
        .into(_db.spaceMembers)
        .insertOnConflictUpdate(
          db.SpaceMembersCompanion.insert(
            spaceId: spaceId,
            userId: user.id,
            displayName: Value(user.displayName),
            joinedAt: Value(now),
            isDeleted: const Value(false),
            updatedAt: Value(now),
          ),
        );
  }

  @override
  Future<Invite> createInvite(String spaceId) async {
    final user = _user();
    return _online(() async {
      final space = await (_db.select(
        _db.spaces,
      )..where((s) => s.id.equals(spaceId))).getSingle();
      if (!space.isShared) {
        await _remote.createSpace(
          RemoteSpace(
            id: space.id,
            name: space.name,
            ownerId: user.id,
            memberIds: [user.id],
          ),
        );
        await _db.transaction(() async {
          await (_db.update(
            _db.spaces,
          )..where((s) => s.id.equals(spaceId))).write(
            db.SpacesCompanion(
              ownerId: Value(user.id),
              isShared: const Value(true),
              updatedAt: Value(_clock()),
            ),
          );
          await _saveSelf(spaceId, user);
        });
      }

      // A clash is very unlikely, but a live code must not be overwritten.
      var code = _newCode();
      for (var i = 0; i < 3; i++) {
        final existing = await _remote.readInvite(code);
        if (existing == null || existing.expiresAt.isBefore(_clock())) break;
        code = _newCode();
      }
      final invite = RemoteInvite(
        code: code,
        spaceId: spaceId,
        createdBy: user.id,
        expiresAt: _clock().add(SharingRepository.inviteLifetime),
      );
      await _remote.saveInvite(invite);
      return Invite(
        code: code,
        spaceId: spaceId,
        expiresAt: invite.expiresAt,
      );
    });
  }

  @override
  Future<String> joinWithCode(String input) async {
    final user = _user();
    final code =
        InviteCode.normalize(input) ??
        (throw const SharingException(SharingError.invalidCode));
    return _online(() async {
      final invite =
          await _remote.readInvite(code) ??
          (throw const SharingException(SharingError.invalidCode));
      if (invite.expiresAt.isBefore(_clock())) {
        throw const SharingException(SharingError.expiredCode);
      }
      await _remote.joinSpace(
        spaceId: invite.spaceId,
        userId: user.id,
        inviteCode: code,
      );
      final space =
          await _remote.readSpace(invite.spaceId) ??
          (throw const SharingException(SharingError.invalidCode));
      await _db.transaction(() async {
        await _db
            .into(_db.spaces)
            .insertOnConflictUpdate(
              db.SpacesCompanion.insert(
                id: space.id,
                name: space.name,
                ownerId: space.ownerId,
                isShared: const Value(true),
                isDeleted: const Value(false),
                updatedAt: Value(_clock()),
              ),
            );
        final existing =
            await (_db.select(_db.spaceMembers)..where(
                  (m) => m.spaceId.equals(space.id) & m.userId.equals(user.id),
                ))
                .getSingleOrNull();
        if (existing == null || existing.isDeleted) {
          await _saveSelf(space.id, user);
        }
      });
      await _spaces.selectSpace(space.id);
      return space.id;
    });
  }

  @override
  Future<void> leaveSpace(String spaceId) async {
    final user = _user();
    final space = await (_db.select(
      _db.spaces,
    )..where((s) => s.id.equals(spaceId))).getSingle();
    if (space.ownerId == user.id) {
      throw const SharingException(SharingError.ownerCannotLeave);
    }
    await _online(() async {
      final now = _clock();
      final self =
          await (_db.select(_db.spaceMembers)..where(
                (m) => m.spaceId.equals(spaceId) & m.userId.equals(user.id),
              ))
              .getSingleOrNull();
      if (self != null) {
        // Tell the others before access is gone.
        await _remote.upsertDocs(spaceId, SyncEngine.membersCollection, [
          memberToDoc(self.copyWith(isDeleted: true, updatedAt: now)),
        ]);
      }
      await _remote.leaveSpace(spaceId: spaceId, userId: user.id);
      await _spaces.selectSpace(null);
      await (_db.update(_db.spaces)..where((s) => s.id.equals(spaceId))).write(
        db.SpacesCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
      );
    });
  }
}
