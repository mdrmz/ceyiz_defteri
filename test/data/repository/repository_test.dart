import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:ceyiz_defteri/data/models/item.dart';
import 'package:ceyiz_defteri/data/repository/drift_budget_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_category_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_item_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_space_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftSpaceRepository spaces;
  late DriftCategoryRepository categories;
  late DriftItemRepository items;
  late DriftBudgetRepository budgets;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    spaces = DriftSpaceRepository(db);
    categories = DriftCategoryRepository(db);
    items = DriftItemRepository(db);
    budgets = DriftBudgetRepository(db);
  });

  tearDown(() => db.close());

  Future<String> localSpace() => spaces.ensureLocalSpace(
    name: 'Çeyizim',
    seeds: [
      (name: 'Mutfak', icon: 'kitchen', items: []),
      (name: 'Banyo', icon: 'bathtub', items: []),
    ],
  );

  group('SpaceRepository', () {
    test('creates the local space once, with seeded categories', () async {
      final first = await localSpace();
      final second = await localSpace();

      expect(second, first);
      expect(await db.select(db.spaces).get(), hasLength(1));
      final seeded = await categories.watchCategories(first).first;
      expect(seeded.map((c) => c.name), ['Mutfak', 'Banyo']);
      expect(seeded.map((c) => c.sortOrder), [0, 1]);
    });

    test('creates starter items with the space, only once', () async {
      Future<String> withItems() => spaces.ensureLocalSpace(
        name: 'Çeyizim',
        seeds: [
          (
            name: 'Mutfak',
            icon: 'kitchen',
            items: [
              (name: 'Tencere seti', quantity: 1),
              (name: 'Çay takımı', quantity: 1),
            ],
          ),
          (
            name: 'Yatak Odası',
            icon: 'bed',
            items: [(name: 'Yastık', quantity: 2)],
          ),
        ],
      );
      final spaceId = await withItems();
      await withItems();

      final seededCategories = await categories.watchCategories(spaceId).first;
      final seededItems = await items.watchItems(spaceId).first;
      expect(seededItems, hasLength(3));
      final pillow = seededItems.singleWhere((i) => i.name == 'Yastık');
      expect(pillow.quantity, 2);
      expect(pillow.categoryId, seededCategories[1].id);
      expect(pillow.status, ItemStatus.planned);
      expect(pillow.plannedPrice, isNull);
    });
  });

  group('CategoryRepository', () {
    test('create appends to the end and trims the name', () async {
      final spaceId = await localSpace();
      final created = await categories.createCategory(
        spaceId: spaceId,
        name: '  Salon ',
        icon: 'weekend',
      );

      expect(created.name, 'Salon');
      expect(created.sortOrder, 2);
      final all = await categories.watchCategories(spaceId).first;
      expect(all.last.id, created.id);
    });

    test('update changes name, icon and updatedAt', () async {
      final spaceId = await localSpace();
      final before = (await categories.watchCategories(spaceId).first).first;
      await Future<void>.delayed(const Duration(milliseconds: 5));

      await categories.updateCategory(before.id, name: 'Kiler', icon: 'dining');

      final after = (await categories.watchCategories(spaceId).first).first;
      expect(after.name, 'Kiler');
      expect(after.icon, 'dining');
      expect(after.updatedAt.isAfter(before.updatedAt), isTrue);
    });

    test('reorder saves the new order', () async {
      final spaceId = await localSpace();
      final ids = (await categories.watchCategories(spaceId).first)
          .map((c) => c.id)
          .toList();

      await categories.reorderCategories(ids.reversed.toList());

      final reordered = await categories.watchCategories(spaceId).first;
      expect(reordered.map((c) => c.name), ['Banyo', 'Mutfak']);
    });

    test('delete soft deletes the category and its items', () async {
      final spaceId = await localSpace();
      final all = await categories.watchCategories(spaceId).first;
      final kitchen = all.first;
      final bath = all.last;
      await items.createItem(
        spaceId,
        ItemInput(categoryId: kitchen.id, name: 'Tencere'),
      );
      await items.createItem(
        spaceId,
        ItemInput(categoryId: bath.id, name: 'Havlu'),
      );

      await categories.deleteCategory(kitchen.id);

      final remaining = await categories.watchCategories(spaceId).first;
      expect(remaining.map((c) => c.id), [bath.id]);
      final remainingItems = await items.watchItems(spaceId).first;
      expect(remainingItems.map((i) => i.name), ['Havlu']);

      final rows = await db.select(db.items).get();
      expect(rows, hasLength(2), reason: 'rows are kept for sync');
      final deletedCategory = await (db.select(
        db.categories,
      )..where((c) => c.id.equals(kitchen.id))).getSingle();
      expect(deletedCategory.isDeleted, isTrue);
    });
  });

  group('ItemRepository', () {
    test('lists items with the same date in Turkish order', () async {
      final spaceId = await localSpace();
      final cats = await categories.watchCategories(spaceId).first;

      await items.createItems(spaceId, [
        for (final name in ['Ütü', 'Zeytinlik', 'Çaydanlık', 'Cezve'])
          ItemInput(categoryId: cats.first.id, name: name),
      ]);

      final all = await items.watchItems(spaceId).first;
      expect(all.map((i) => i.name), [
        'Cezve',
        'Çaydanlık',
        'Ütü',
        'Zeytinlik',
      ]);
    });

    test('createItems adds every item at once', () async {
      final spaceId = await localSpace();
      final cats = await categories.watchCategories(spaceId).first;

      await items.createItems(spaceId, [
        ItemInput(categoryId: cats.first.id, name: ' Çaydanlık '),
        ItemInput(categoryId: cats.last.id, name: 'Bornoz seti', quantity: 2),
      ]);

      final all = await items.watchItems(spaceId).first;
      expect(all.map((i) => i.name), ['Bornoz seti', 'Çaydanlık']);
      expect(all.first.quantity, 2);
      expect(all.first.categoryId, cats.last.id);
    });

    test('create, update and delete an item', () async {
      final spaceId = await localSpace();
      final cats = await categories.watchCategories(spaceId).first;

      final created = await items.createItem(
        spaceId,
        ItemInput(
          categoryId: cats.first.id,
          name: ' Çaydanlık ',
          quantity: 2,
          plannedPrice: 75000,
          note: '   ',
        ),
      );
      expect(created.name, 'Çaydanlık');
      expect(created.quantity, 2);
      expect(created.plannedPrice, 75000);
      expect(created.paidPrice, isNull);
      expect(created.note, isNull);
      expect(created.status, ItemStatus.planned);

      await items.updateItem(
        created.id,
        ItemInput(
          categoryId: cats.last.id,
          name: 'Çelik çaydanlık',
          quantity: 1,
          plannedPrice: 80000,
          paidPrice: 72000,
          note: 'İndirimde',
        ),
      );
      final updated = await items.watchItem(created.id).first;
      expect(updated, isNotNull);
      expect(updated!.name, 'Çelik çaydanlık');
      expect(updated.categoryId, cats.last.id);
      expect(updated.paidPrice, 72000);
      expect(updated.note, 'İndirimde');
      expect(updated.createdAt, created.createdAt);

      await items.deleteItem(created.id);
      expect(await items.watchItem(created.id).first, isNull);
      expect(await items.watchItems(spaceId).first, isEmpty);
    });

    test('watchItems emits when items change', () async {
      final spaceId = await localSpace();
      final cats = await categories.watchCategories(spaceId).first;

      final emitted = items.watchItems(spaceId).map((list) => list.length);
      final expectation = expectLater(emitted, emitsInOrder([0, 1]));
      await Future<void>.delayed(Duration.zero);
      await items.createItem(
        spaceId,
        ItemInput(categoryId: cats.first.id, name: 'Kaşık seti'),
      );
      await expectation;
    });
  });

  group('ItemRepository status', () {
    test(
      'markBought sets status and paid price, markPlanned keeps the price',
      () async {
        final spaceId = await localSpace();
        final cats = await categories.watchCategories(spaceId).first;
        final created = await items.createItem(
          spaceId,
          ItemInput(
            categoryId: cats.first.id,
            name: 'Ütü',
            plannedPrice: 150000,
          ),
        );

        await items.markBought(created.id, paidPrice: 139900);
        var item = (await items.watchItem(created.id).first)!;
        expect(item.status, ItemStatus.bought);
        expect(item.paidPrice, 139900);
        expect(item.plannedPrice, 150000);
        expect(await db.spentInSpace(spaceId), 139900);

        await items.markPlanned(created.id);
        item = (await items.watchItem(created.id).first)!;
        expect(item.status, ItemStatus.planned);
        expect(item.paidPrice, 139900);
        expect(await db.spentInSpace(spaceId), 0);
      },
    );
  });

  group('BudgetRepository', () {
    test('is 0 until set, then upserts the total', () async {
      final spaceId = await localSpace();
      expect(await budgets.watchTotalBudget(spaceId).first, 0);

      await budgets.setTotalBudget(spaceId, 5000000);
      expect(await budgets.watchTotalBudget(spaceId).first, 5000000);

      await budgets.setTotalBudget(spaceId, 7500000);
      expect(await budgets.watchTotalBudget(spaceId).first, 7500000);
      expect(await db.select(db.budgets).get(), hasLength(1));
    });

    test('rejects a negative total', () async {
      final spaceId = await localSpace();
      expect(() => budgets.setTotalBudget(spaceId, -1), throwsArgumentError);
    });
  });
}
