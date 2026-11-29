import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../../core/utils/turkish_collation.dart';
import '../drift/app_database.dart' as db;
import '../models/item_category.dart';
import '../photos/photo_storage.dart';
import 'category_repository.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db, {this._photoStorage});

  final db.AppDatabase _db;
  final PhotoStorage? _photoStorage;

  static ItemCategory _toModel(db.Category row) => ItemCategory(
    id: row.id,
    spaceId: row.spaceId,
    name: row.name,
    icon: row.icon,
    sortOrder: row.sortOrder,
    updatedAt: row.updatedAt,
  );

  @override
  Stream<List<ItemCategory>> watchCategories(String spaceId) {
    final query = _db.select(_db.categories)
      ..where((c) => c.spaceId.equals(spaceId) & c.isDeleted.equals(false));
    return query.watch().map(
      (rows) => rows.map(_toModel).toList()
        ..sort((a, b) {
          final byOrder = a.sortOrder.compareTo(b.sortOrder);
          return byOrder != 0 ? byOrder : compareTurkish(a.name, b.name);
        }),
    );
  }

  @override
  Future<ItemCategory> createCategory({
    required String spaceId,
    required String name,
    required String icon,
  }) async {
    final maxOrder = _db.categories.sortOrder.max();
    final orderQuery = _db.selectOnly(_db.categories)
      ..addColumns([maxOrder])
      ..where(
        _db.categories.spaceId.equals(spaceId) &
            _db.categories.isDeleted.equals(false),
      );
    final current = (await orderQuery.getSingle()).read(maxOrder);

    final row = await _db
        .into(_db.categories)
        .insertReturning(
          db.CategoriesCompanion.insert(
            id: newId(),
            spaceId: spaceId,
            name: name.trim(),
            icon: Value(icon),
            sortOrder: Value(current == null ? 0 : current + 1),
            updatedAt: Value(DateTime.now()),
          ),
        );
    return _toModel(row);
  }

  @override
  Future<void> updateCategory(
    String id, {
    required String name,
    required String icon,
  }) async {
    await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
      db.CategoriesCompanion(
        name: Value(name.trim()),
        icon: Value(icon),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> reorderCategories(List<String> orderedIds) {
    final now = DateTime.now();
    return _db.transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (_db.update(
          _db.categories,
        )..where((c) => c.id.equals(orderedIds[i]))).write(
          db.CategoriesCompanion(sortOrder: Value(i), updatedAt: Value(now)),
        );
      }
    });
  }

  @override
  Future<void> deleteCategory(String id) async {
    final now = DateTime.now();
    final paths = await _db.transaction(() async {
      final photoPaths = await _db.softDeletePhotosOfItems(
        (i) => i.categoryId.equals(id) & i.isDeleted.equals(false),
        now,
      );
      await (_db.update(_db.items)
            ..where((i) => i.categoryId.equals(id) & i.isDeleted.equals(false)))
          .write(
            db.ItemsCompanion(
              isDeleted: const Value(true),
              updatedAt: Value(now),
            ),
          );
      await (_db.update(_db.categories)..where((c) => c.id.equals(id))).write(
        db.CategoriesCompanion(
          isDeleted: const Value(true),
          updatedAt: Value(now),
        ),
      );
      return photoPaths;
    });
    for (final path in paths) {
      await _photoStorage?.delete(path);
    }
  }
}
