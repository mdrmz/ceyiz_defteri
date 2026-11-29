import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:ceyiz_defteri/core/widgets/ceyiz_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

Finder checkboxOf(String id) => find.byKey(ValueKey('item-bought-$id'));

void main() {
  testWidgets('marks an item bought from the list with a prefilled price', (
    tester,
  ) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Ütü', category: 'Elektronik', planned: '1500');
    final id = (await db.select(db.items).getSingle()).id;

    await tester.tap(checkboxOf(id));
    await tester.pumpAndSettle();
    expect(find.text('"Ütü" alındı'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '1500'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('mark-bought-price')),
      '1.399,90',
    );
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();

    final row = await db.select(db.items).getSingle();
    expect(row.status, ItemStatus.bought);
    expect(row.paidPrice, 139990);
    expect(find.text('₺1.399,90'), findsOneWidget);
    expect(tester.widget<HeartCheck>(checkboxOf(id)).value, isTrue);

    // Unchecking moves it back and keeps the paid price.
    await tester.tap(checkboxOf(id));
    await tester.pumpAndSettle();
    final back = await db.select(db.items).getSingle();
    expect(back.status, ItemStatus.planned);
    expect(back.paidPrice, 139990);
    expect(find.text('₺1.500,00'), findsOneWidget);
  });

  testWidgets('cancel and invalid price leave the item planned', (
    tester,
  ) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Nevresim', category: 'Tekstil');
    final id = (await db.select(db.items).getSingle()).id;

    await tester.tap(checkboxOf(id));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mark-bought-price')),
      'abc',
    );
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(
      find.text('Geçerli bir tutar girin, örneğin 1.250,50.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect((await db.select(db.items).getSingle()).status, ItemStatus.planned);
  });

  testWidgets('an empty price marks the item bought without a price', (
    tester,
  ) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Nevresim', category: 'Tekstil');
    final id = (await db.select(db.items).getSingle()).id;

    await tester.tap(checkboxOf(id));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();

    final row = await db.select(db.items).getSingle();
    expect(row.status, ItemStatus.bought);
    expect(row.paidPrice, isNull);
  });

  testWidgets('toggles status from the detail page', (tester) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Halı', category: 'Salon', planned: '4000');

    await tester.tap(find.text('Halı'));
    await tester.pumpAndSettle();
    expect(find.text('Alınacak'), findsOneWidget);

    await tester.tap(find.text('Alındı olarak işaretle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();

    expect((await db.select(db.items).getSingle()).status, ItemStatus.bought);
    expect(find.text('Alındı'), findsOneWidget);
    expect(find.text('Alınacaklara geri al'), findsOneWidget);

    await tester.tap(find.text('Alınacaklara geri al'));
    await tester.pumpAndSettle();
    expect((await db.select(db.items).getSingle()).status, ItemStatus.planned);
  });

  testWidgets('filters the list by status', (tester) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Çaydanlık', category: 'Mutfak');
    await addItem(tester, name: 'Bornoz', category: 'Banyo');
    final bornoz = await (db.select(
      db.items,
    )..where((i) => i.name.equals('Bornoz'))).getSingle();

    await tester.tap(checkboxOf(bornoz.id));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();

    Finder segment(String label) => find.descendant(
      of: find.byKey(const ValueKey('status-filter')),
      matching: find.text(label),
    );

    await tester.tap(segment('Alındı'));
    await tester.pumpAndSettle();
    expect(find.text('Bornoz'), findsOneWidget);
    expect(find.text('Çaydanlık'), findsNothing);

    await tester.tap(segment('Alınacak'));
    await tester.pumpAndSettle();
    expect(find.text('Bornoz'), findsNothing);
    expect(find.text('Çaydanlık'), findsOneWidget);

    // Category filter combined with a status that has no match.
    await tester.tap(find.widgetWithText(StitchChip, 'Banyo'));
    await tester.pumpAndSettle();
    expect(find.text('Bu filtreye uyan eşya yok.'), findsOneWidget);
  });
}
