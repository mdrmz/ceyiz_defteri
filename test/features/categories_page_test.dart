import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<void> openCategories(WidgetTester tester) async {
  await tester.tap(find.text('Kategoriler'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows seeded categories', (tester) async {
    await pumpTestApp(tester);
    await openCategories(tester);

    for (final name in ['Mutfak', 'Yatak Odası', 'Banyo', 'Salon']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Eşya yok'), findsWidgets);
  });

  testWidgets('adds a category and validates the name', (tester) async {
    final db = await pumpTestApp(tester);
    await openCategories(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Bu alan zorunlu.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Balkon');
    await tester.tap(find.byKey(const ValueKey('icon-spa')));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    final rows = await (db.select(
      db.categories,
    )..where((c) => c.name.equals('Balkon'))).get();
    expect(rows.single.icon, 'spa');
    await tester.scrollUntilVisible(find.text('Balkon'), 100);
    expect(find.text('Balkon'), findsOneWidget);
  });

  testWidgets('edits a category by tapping it', (tester) async {
    await pumpTestApp(tester);
    await openCategories(tester);

    await tester.tap(find.text('Banyo'));
    await tester.pumpAndSettle();
    expect(find.text('Kategoriyi düzenle'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Banyo ve WC');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Banyo ve WC'), findsOneWidget);
    expect(find.text('Banyo'), findsNothing);
  });

  testWidgets('deletes a category after confirming', (tester) async {
    final db = await pumpTestApp(tester);
    await openCategories(tester);
    final kitchen = await (db.select(
      db.categories,
    )..where((c) => c.name.equals('Mutfak'))).getSingle();
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            id: 'i1',
            spaceId: kitchen.spaceId,
            categoryId: kitchen.id,
            name: 'Tencere',
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('1 eşya'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('içindeki 1 eşya silinecek'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text('Mutfak'), findsNothing);
    expect(find.text('Kategori silindi.'), findsOneWidget);
  });
}
