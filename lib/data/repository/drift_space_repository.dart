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
      return spaceId;
    });
  }
}
