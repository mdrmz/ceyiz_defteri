import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Spaces,
    SpaceMembers,
    Categories,
    Items,
    ItemPhotos,
    Budgets,
    LocalSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ceyiz_defteri'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(spaces, spaces.isShared);
        await m.addColumn(spaceMembers, spaceMembers.displayName);
        await m.createTable(localSettings);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// The device-only setting [key], or null when it is not set.
  Future<String?> readSetting(String key) async {
    final row = await (select(
      localSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String? value) async {
    if (value == null) {
      await (delete(localSettings)..where((s) => s.key.equals(key))).go();
    } else {
      await into(localSettings).insertOnConflictUpdate(
        LocalSettingsCompanion.insert(key: key, value: value),
      );
    }
  }

  /// Sum of `paidPrice` of bought, non-deleted items in a space, in kuruş.
  Future<int> spentInSpace(String spaceId) async {
    final sum = items.paidPrice.sum();
    final query = selectOnly(items)
      ..addColumns([sum])
      ..where(
        items.spaceId.equals(spaceId) &
            items.status.equalsValue(ItemStatus.bought) &
            items.isDeleted.equals(false),
      );
    final row = await query.getSingle();
    return row.read(sum) ?? 0;
  }

  /// Soft deletes the non-deleted photos whose item matches [itemFilter]
  /// and returns their local paths, so the caller can remove the files
  /// after the transaction commits.
  Future<List<String>> softDeletePhotosOfItems(
    Expression<bool> Function($ItemsTable i) itemFilter,
    DateTime now,
  ) async {
    final itemIds = selectOnly(items)
      ..addColumns([items.id])
      ..where(itemFilter(items));
    final filter =
        itemPhotos.itemId.isInQuery(itemIds) &
        itemPhotos.isDeleted.equals(false);
    final rows = await (select(itemPhotos)..where((_) => filter)).get();
    await (update(itemPhotos)..where((_) => filter)).write(
      ItemPhotosCompanion(isDeleted: const Value(true), updatedAt: Value(now)),
    );
    return [for (final row in rows) ?row.localPath];
  }
}
