import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../drift/app_database.dart' as db;
import '../models/space_sharing.dart';
import 'space_repository.dart';

/// Device settings used by spaces.
abstract final class SpaceSettings {
  static const homeSpaceId = 'space.home';
  static const selectedSpaceId = 'space.selected';
}

class DriftSpaceRepository implements SpaceRepository {
  DriftSpaceRepository(this._db);

  final db.AppDatabase _db;

  @override
  Future<String> ensureLocalSpace({
    required String name,
    required List<CategorySeed> seeds,
  }) {
    return _db.transaction(() async {
      final homeId = await _db.readSetting(SpaceSettings.homeSpaceId);
      if (homeId != null && await _spaceExists(homeId)) return homeId;

      // Databases from before sharing have no setting; their home space is
      // the oldest one still owned locally.
      final existing =
          await (_db.select(_db.spaces)
                ..where(
                  (s) =>
                      s.ownerId.equals(SpaceRepository.localOwnerId) &
                      s.isDeleted.equals(false),
                )
                ..orderBy([(s) => OrderingTerm.asc(s.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      if (existing != null) {
        await _db.writeSetting(SpaceSettings.homeSpaceId, existing.id);
        return existing.id;
      }

      final spaceId = newId();
      await _db
          .into(_db.spaces)
          .insert(
            db.SpacesCompanion.insert(
              id: spaceId,
              name: name,
              ownerId: SpaceRepository.localOwnerId,
            ),
          );
      final categoryIds = [for (final _ in seeds) newId()];
      // Same timestamp for every starter item, so the list orders them by
      // name within each category.
      final now = DateTime.now();
      await _db.batch((batch) {
        batch.insertAll(_db.categories, [
          for (var i = 0; i < seeds.length; i++)
            db.CategoriesCompanion.insert(
              id: categoryIds[i],
              spaceId: spaceId,
              name: seeds[i].name,
              icon: Value(seeds[i].icon),
              sortOrder: Value(i),
            ),
        ]);
        batch.insertAll(_db.items, [
          for (var i = 0; i < seeds.length; i++)
            for (final item in seeds[i].items)
              db.ItemsCompanion.insert(
                id: newId(),
                spaceId: spaceId,
                categoryId: categoryIds[i],
                name: item.name,
                quantity: Value(item.quantity),
                createdAt: Value(now),
                updatedAt: Value(now),
              ),
        ]);
      });
      await _db.writeSetting(SpaceSettings.homeSpaceId, spaceId);
      return spaceId;
    });
  }

  Future<bool> _spaceExists(String id) async {
    final row =
        await (_db.select(_db.spaces)
              ..where((s) => s.id.equals(id) & s.isDeleted.equals(false)))
            .getSingleOrNull();
    return row != null;
  }

  @override
  Stream<String?> watchSelectedSpaceId() {
    final query = _db.select(_db.localSettings).join([
      innerJoin(
        _db.spaces,
        _db.spaces.id.equalsExp(_db.localSettings.value) &
            _db.spaces.isDeleted.equals(false),
      ),
    ])..where(_db.localSettings.key.equals(SpaceSettings.selectedSpaceId));
    return query
        .watchSingleOrNull()
        .map((row) => row?.readTable(_db.spaces).id)
        .distinct();
  }

  @override
  Future<void> selectSpace(String? spaceId) =>
      _db.writeSetting(SpaceSettings.selectedSpaceId, spaceId);

  @override
  Stream<SpaceSharing> watchSharing(String spaceId) {
    final query =
        _db.select(_db.spaces).join([
            leftOuterJoin(
              _db.spaceMembers,
              _db.spaceMembers.spaceId.equalsExp(_db.spaces.id) &
                  _db.spaceMembers.isDeleted.equals(false),
            ),
          ])
          ..where(_db.spaces.id.equals(spaceId))
          ..orderBy([OrderingTerm.asc(_db.spaceMembers.joinedAt)]);
    return query.watch().where((rows) => rows.isNotEmpty).map((rows) {
      final space = rows.first.readTable(_db.spaces);
      final members = [
        for (final row in rows)
          if (row.readTableOrNull(_db.spaceMembers) case final m?)
            SpaceMember(
              userId: m.userId,
              displayName: m.displayName,
              isOwner: m.userId == space.ownerId,
            ),
      ];
      return SpaceSharing(
        spaceId: space.id,
        isShared: space.isShared,
        ownerId: space.ownerId,
        members: [
          ...members.where((m) => m.isOwner),
          ...members.where((m) => !m.isOwner),
        ],
      );
    }).distinct();
  }
}
