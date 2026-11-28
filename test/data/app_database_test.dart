import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  Future<void> seedSpaceAndCategory() async {
    await db
        .into(db.spaces)
        .insert(SpacesCompanion.insert(id: 's1', name: 'Çeyiz', ownerId: 'u1'));
    await db
        .into(db.categories)
        .insert(
          CategoriesCompanion.insert(id: 'c1', spaceId: 's1', name: 'Mutfak'),
        );
  }

  test('item gets defaults on insert', () async {
    await seedSpaceAndCategory();
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i1',
            spaceId: 's1',
            categoryId: 'c1',
            name: 'Tencere seti',
          ),
        );

    final item = await db.select(db.items).getSingle();
    expect(item.status, ItemStatus.planned);
    expect(item.quantity, 1);
    expect(item.isDeleted, isFalse);
    expect(item.plannedPrice, isNull);
  });

  test('foreign keys are enforced', () async {
    expect(
      () => db
          .into(db.categories)
          .insert(
            CategoriesCompanion.insert(
              id: 'c1',
              spaceId: 'missing',
              name: 'Mutfak',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });

  test('spentInSpace sums paid price of bought items only', () async {
    await seedSpaceAndCategory();
    Future<void> addItem(
      String id,
      ItemStatus status,
      int? paid, {
      bool deleted = false,
    }) {
      return db
          .into(db.items)
          .insert(
            ItemsCompanion.insert(
              id: id,
              spaceId: 's1',
              categoryId: 'c1',
              name: id,
              status: Value(status),
              paidPrice: Value(paid),
              isDeleted: Value(deleted),
            ),
          );
    }

    await addItem('a', ItemStatus.bought, 150000);
    await addItem('b', ItemStatus.bought, 25050);
    await addItem('c', ItemStatus.planned, 99900);
    await addItem('d', ItemStatus.bought, 10000, deleted: true);

    expect(await db.spentInSpace('s1'), 175050);
    expect(await db.spentInSpace('other'), 0);
  });
}
