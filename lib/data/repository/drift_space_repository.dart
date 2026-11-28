import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../drift/app_database.dart' as db;
import 'space_repository.dart';

class DriftSpaceRepository implements SpaceRepository {
  DriftSpaceRepository(this._db);

  final db.AppDatabase _db;

  @override
  Future<String> ensureLocalSpace({
    required String name,
    required List<CategorySeed> seeds,
  }) {
    return _db.transaction(() async {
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
      if (existing != null) return existing.id;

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
      await _db.batch((batch) {
        batch.insertAll(_db.categories, [
          for (var i = 0; i < seeds.length; i++)
            db.CategoriesCompanion.insert(
              id: newId(),
              spaceId: spaceId,
              name: seeds[i].name,
              icon: Value(seeds[i].icon),
              sortOrder: Value(i),
            ),
        ]);
      });
      return spaceId;
    });
  }
}
