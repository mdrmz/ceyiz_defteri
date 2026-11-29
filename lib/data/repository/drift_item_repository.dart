import 'package:drift/drift.dart';

import '../../core/utils/id_generator.dart';
import '../../core/utils/turkish_collation.dart';
import '../drift/app_database.dart' as db;
import '../models/item.dart';
import '../photos/photo_storage.dart';
import 'item_repository.dart';

class DriftItemRepository implements ItemRepository {
  DriftItemRepository(this._db, {this._photoStorage});

  final db.AppDatabase _db;
  final PhotoStorage? _photoStorage;

  static Item _toModel(db.Item row) => Item(
    id: row.id,
    spaceId: row.spaceId,
    categoryId: row.categoryId,
    name: row.name,
    quantity: row.quantity,
    plannedPrice: row.plannedPrice,
    paidPrice: row.paidPrice,
    status: row.status,
    note: row.note,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  static String? _cleanNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  Stream<List<Item>> watchItems(String spaceId) {
    final query = _db.select(_db.items)
      ..where((i) => i.spaceId.equals(spaceId) & i.isDeleted.equals(false));
    return query.watch().map(
      (rows) => rows.map(_toModel).toList()
        ..sort((a, b) {
          final byDate = b.createdAt.compareTo(a.createdAt);
          return byDate != 0 ? byDate : compareTurkish(a.name, b.name);
        }),
    );
  }

  @override
  Stream<Item?> watchItem(String id) {
    final query = _db.select(_db.items)
      ..where((i) => i.id.equals(id) & i.isDeleted.equals(false));
    return query.watchSingleOrNull().map(
      (row) => row == null ? null : _toModel(row),
    );
  }

  @override
  Future<Item> createItem(String spaceId, ItemInput input) async {
    final now = DateTime.now();
    final row = await _db
        .into(_db.items)
        .insertReturning(
          db.ItemsCompanion.insert(
            id: newId(),
            spaceId: spaceId,
            categoryId: input.categoryId,
            name: input.name.trim(),
            quantity: Value(input.quantity),
            plannedPrice: Value(input.plannedPrice),
            paidPrice: Value(input.paidPrice),
            note: Value(_cleanNote(input.note)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    return _toModel(row);
  }

  @override
  Future<void> createItems(String spaceId, List<ItemInput> inputs) async {
    final now = DateTime.now();
    await _db.batch((batch) {
      batch.insertAll(_db.items, [
        for (final input in inputs)
          db.ItemsCompanion.insert(
            id: newId(),
            spaceId: spaceId,
            categoryId: input.categoryId,
            name: input.name.trim(),
            quantity: Value(input.quantity),
            plannedPrice: Value(input.plannedPrice),
            paidPrice: Value(input.paidPrice),
            note: Value(_cleanNote(input.note)),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
      ]);
    });
  }

  @override
  Future<void> updateItem(String id, ItemInput input) async {
    await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
      db.ItemsCompanion(
        categoryId: Value(input.categoryId),
        name: Value(input.name.trim()),
        quantity: Value(input.quantity),
        plannedPrice: Value(input.plannedPrice),
        paidPrice: Value(input.paidPrice),
        note: Value(_cleanNote(input.note)),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> markBought(String id, {required int? paidPrice}) async {
    await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
      db.ItemsCompanion(
        status: const Value(ItemStatus.bought),
        paidPrice: Value(paidPrice),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> markPlanned(String id) async {
    await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
      db.ItemsCompanion(
        status: const Value(ItemStatus.planned),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    final now = DateTime.now();
    final paths = await _db.transaction(() async {
      await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
        db.ItemsCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
      );
      return _db.softDeletePhotosOfItems((i) => i.id.equals(id), now);
    });
    for (final path in paths) {
      await _photoStorage?.delete(path);
    }
  }
}
