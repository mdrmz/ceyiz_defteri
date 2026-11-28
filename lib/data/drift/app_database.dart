import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Spaces, SpaceMembers, Categories, Items, ItemPhotos, Budgets],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ceyiz_defteri'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
}
