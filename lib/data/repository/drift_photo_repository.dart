import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../drift/app_database.dart' as db;
import '../models/item_photo.dart';
import '../photos/photo_storage.dart';
import 'photo_repository.dart';

class DriftPhotoRepository implements PhotoRepository {
  DriftPhotoRepository(this._db, this._storage);

  final db.AppDatabase _db;
  final PhotoStorage _storage;

  static ItemPhoto _toModel(db.ItemPhoto row) => ItemPhoto(
    id: row.id,
    itemId: row.itemId,
    localPath: row.localPath,
    remoteUrl: row.remoteUrl,
    sortOrder: row.sortOrder,
    createdAt: row.createdAt,
  );

  SimpleSelectStatement<db.$ItemPhotosTable, db.ItemPhoto> _photosOf(
    String itemId,
  ) {
    return _db.select(_db.itemPhotos)
      ..where((p) => p.itemId.equals(itemId) & p.isDeleted.equals(false))
      ..orderBy([
        (p) => OrderingTerm.asc(p.sortOrder),
        (p) => OrderingTerm.asc(p.createdAt),
      ]);
  }

  @override
  Stream<List<ItemPhoto>> watchPhotos(String itemId) =>
      _photosOf(itemId).watch().map((rows) => rows.map(_toModel).toList());

  @override
  Stream<Map<String, ItemPhoto>> watchCoverPhotos(String spaceId) {
    final query =
        _db.select(_db.itemPhotos).join([
            innerJoin(
              _db.items,
              _db.items.id.equalsExp(_db.itemPhotos.itemId),
              useColumns: false,
            ),
          ])
          ..where(
            _db.items.spaceId.equals(spaceId) &
                _db.items.isDeleted.equals(false) &
                _db.itemPhotos.isDeleted.equals(false),
          )
          ..orderBy([
            OrderingTerm.asc(_db.itemPhotos.sortOrder),
            OrderingTerm.asc(_db.itemPhotos.createdAt),
          ]);
    return query.watch().map((rows) {
      final covers = <String, ItemPhoto>{};
      for (final row in rows) {
        final photo = _toModel(row.readTable(_db.itemPhotos));
        covers.putIfAbsent(photo.itemId, () => photo);
      }
      return covers;
    });
  }

  @override
  Future<ItemPhoto> addPhoto(String itemId, String sourcePath) async {
    final existing = await _photosOf(itemId).get();
    if (existing.length >= PhotoRepository.maxPhotosPerItem) {
      throw const PhotoLimitReachedException();
    }
    final localPath = await _storage.save(sourcePath);
    final nextOrder = existing.isEmpty ? 0 : existing.last.sortOrder + 1;
    final now = DateTime.now();
    try {
      final row = await _db
          .into(_db.itemPhotos)
          .insertReturning(
            db.ItemPhotosCompanion.insert(
              id: newId(),
              itemId: itemId,
              localPath: Value(localPath),
              sortOrder: Value(nextOrder),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
      return _toModel(row);
    } catch (_) {
      await _storage.delete(localPath);
      rethrow;
    }
  }

  @override
  Future<void> deletePhoto(String id) async {
    final row = await (_db.select(
      _db.itemPhotos,
    )..where((p) => p.id.equals(id))).getSingleOrNull();
    if (row == null) return;
    await (_db.update(_db.itemPhotos)..where((p) => p.id.equals(id))).write(
      db.ItemPhotosCompanion(
        isDeleted: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    final path = row.localPath;
    if (path != null) await _storage.delete(path);
  }
}
