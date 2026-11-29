import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:ceyiz_defteri/data/templates/starter_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

Future<void> openStarterList(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('open-starter-list')));
  await tester.pumpAndSettle();
}

Future<void> tapStarterItem(WidgetTester tester, String id) async {
  final finder = find.byKey(ValueKey('starter-item-$id'));
  await tester.scrollUntilVisible(finder, 200);
  await tester.tap(finder);
  await tester.pump();
}

Future<void> addSelected(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('starter-add-selected')));
  await tester.pumpAndSettle();
}

Future<String> categoryNameOf(AppDatabase db, Item item) async {
  final category = await (db.select(
    db.categories,
  )..where((c) => c.id.equals(item.categoryId))).getSingle();
  return category.name;
}

void main() {
  final starterCount = starterCategories.fold<int>(
    0,
    (sum, c) => sum + c.items.length,
  );

  testWidgets('first launch fills the list with the starter items', (
    tester,
  ) async {
    final db = await pumpTestApp(tester, seedStarterItems: true);

    final rows = await db.select(db.items).get();
    expect(rows, hasLength(starterCount));
    final pillow = rows.singleWhere((r) => r.name == 'Yastık');
    expect(pillow.quantity, 2);
    expect(await categoryNameOf(db, pillow), 'Yatak Odası');
    expect(find.text('Baharatlık seti'), findsOneWidget);
  });

  testWidgets('adds picked items to their categories', (tester) async {
    final db = await pumpTestApp(tester);

    await tester.ensureVisible(find.text('Hazır listeden ekle'));
    await tester.tap(find.text('Hazır listeden ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Hazır çeyiz listesi'), findsOneWidget);

    await tapStarterItem(tester, 'teaSet');
    await tapStarterItem(tester, 'bathrobeSet');
    expect(find.text('2 eşyayı ekle'), findsOneWidget);
    await addSelected(tester);

    expect(find.text('2 eşya eklendi.'), findsOneWidget);
    final rows = await db.select(db.items).get();
    expect(
      rows.map((r) => r.name),
      unorderedEquals(['Çay takımı', 'Bornoz seti']),
    );
    final bathrobe = rows.singleWhere((r) => r.name == 'Bornoz seti');
    expect(await categoryNameOf(db, bathrobe), 'Banyo');
    expect(find.text('Çay takımı'), findsOneWidget);
  });

  testWidgets('shows items already in the list as added', (tester) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'çay Takımı', category: 'Mutfak');

    await openStarterList(tester);
    final teaSet = find.byKey(const ValueKey('starter-item-teaSet'));
    await tester.scrollUntilVisible(teaSet, 200);
    final tile = tester.widget<CheckboxListTile>(teaSet);
    expect(tile.value, isTrue);
    expect(tile.onChanged, isNull);
    expect(find.text('Listende var'), findsOneWidget);

    // Select all in Mutfak skips the item already added.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('starter-toggle-kitchen')),
      -200,
    );
    await tester.tap(find.byKey(const ValueKey('starter-toggle-kitchen')));
    await tester.pump();
    final kitchen = starterCategories.firstWhere((c) => c.icon == 'kitchen');
    await addSelected(tester);

    final rows = await db.select(db.items).get();
    expect(rows, hasLength(kitchen.items.length));
  });

  testWidgets('recreates a deleted default category', (tester) async {
    final db = await pumpTestApp(tester);
    await db.delete(db.categories).go();

    await openStarterList(tester);
    await tapStarterItem(tester, 'fridge');
    await addSelected(tester);

    final fridge = await db.select(db.items).getSingle();
    expect(fridge.name, 'Buzdolabı');
    expect(await categoryNameOf(db, fridge), 'Elektronik');
    expect(await db.select(db.categories).get(), hasLength(1));
  });
}
