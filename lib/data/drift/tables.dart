import 'package:drift/drift.dart';

import '../models/item_status.dart';

export '../models/item_status.dart';

/// Columns shared by every synced table. `updatedAt` and `isDeleted` let the
/// sync layer (M5) resolve conflicts and propagate soft deletes.
mixin SyncColumns on Table {
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();
}

/// A shared trousseau space that a couple or family works on together.
class Spaces extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get ownerId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Whether the space lives in the cloud and is synced between members.
  BoolColumn get isShared => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Members of a space. Replaces a `memberIds` list so membership changes
/// can be synced row by row.
class SpaceMembers extends Table with SyncColumns {
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get userId => text()();

  /// Name shown to other members, from the member's Google account.
  TextColumn get displayName => text().nullable()();
  DateTimeColumn get joinedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {spaceId, userId};
}

class Categories extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get name => text().withLength(min: 1, max: 60)();

  /// Key of a Material icon, resolved in the UI layer.
  TextColumn get icon => text().withDefault(const Constant('category'))();

  /// Display order. Named `sort_order` because `order` is an SQL keyword.
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Items extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get spaceId => text().references(Spaces, #id)();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get quantity => integer().withDefault(const Constant(1))();

  /// Prices are stored in kuruş (1 TL = 100 kuruş).
  IntColumn get plannedPrice => integer().nullable()();
  IntColumn get paidPrice => integer().nullable()();

  TextColumn get status =>
      textEnum<ItemStatus>().withDefault(Constant(ItemStatus.planned.name))();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Photos of an item. Replaces a `photoUrls` list so each photo can track
/// its local file and its uploaded URL separately (M4, M5).
class ItemPhotos extends Table with SyncColumns {
  TextColumn get id => text()();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get localPath => text().nullable()();
  TextColumn get remoteUrl => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One budget per space. Spent amount is derived from bought items.
class Budgets extends Table with SyncColumns {
  TextColumn get spaceId => text().references(Spaces, #id)();

  /// Total budget in kuruş.
  IntColumn get totalAmount => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {spaceId};
}

/// Device-only key/value settings, such as the space in use. Never synced.
class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
