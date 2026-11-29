import 'package:ceyiz_defteri/core/widgets/ceyiz_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('adds an item and shows it grouped by category', (tester) async {
    final db = await pumpTestApp(tester);

    await addItem(
      tester,
      name: 'Tencere seti',
      category: 'Mutfak',
      quantity: '2',
      planned: '1.250,50',
    );

    final row = await db.select(db.items).getSingle();
    expect(row.name, 'Tencere seti');
    expect(row.quantity, 2);
    expect(row.plannedPrice, 125050);
    expect(find.text('Tencere seti'), findsOneWidget);
    expect(find.text('2 adet'), findsOneWidget);
    expect(find.text('₺1.250,50'), findsOneWidget);
    // Category header above the item.
    expect(find.text('Mutfak'), findsNWidgets(2));
  });

  testWidgets('validates the item form', (tester) async {
    final db = await pumpTestApp(tester);

    await addItem(tester, name: '', quantity: '0', planned: 'abc');

    expect(find.text('Bu alan zorunlu.'), findsOneWidget);
    expect(
      find.text('Adet 1 veya daha büyük bir tam sayı olmalı.'),
      findsOneWidget,
    );
    expect(
      find.text('Geçerli bir tutar girin, örneğin 1.250,50.'),
      findsOneWidget,
    );
    expect(await db.select(db.items).get(), isEmpty);
  });

  testWidgets('filters items by category', (tester) async {
    await pumpTestApp(tester);
    await addItem(tester, name: 'Çaydanlık', category: 'Mutfak');
    await addItem(tester, name: 'Bornoz', category: 'Banyo');

    await tester.tap(find.widgetWithText(StitchChip, 'Banyo'));
    await tester.pumpAndSettle();
    expect(find.text('Bornoz'), findsOneWidget);
    expect(find.text('Çaydanlık'), findsNothing);

    await tester.tap(find.widgetWithText(StitchChip, 'Tümü'));
    await tester.pumpAndSettle();
    expect(find.text('Çaydanlık'), findsOneWidget);
  });

  testWidgets('edits and deletes an item from its detail page', (tester) async {
    final db = await pumpTestApp(tester);
    await addItem(tester, name: 'Havlu', category: 'Banyo', planned: '200');

    await tester.tap(find.text('Havlu'));
    await tester.pumpAndSettle();
    expect(find.text('Eşya detayı'), findsOneWidget);
    expect(find.text('₺200,00'), findsOneWidget);

    await tester.tap(find.byTooltip('Düzenle'));
    await tester.pumpAndSettle();
    expect(find.text('Eşyayı düzenle'), findsOneWidget);
    await fill(tester, 'item-name', 'Havlu seti');
    await fill(tester, 'item-paid-price', '180,90');
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Havlu seti'), findsOneWidget);
    expect(find.text('₺180,90'), findsOneWidget);

    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text('Eşya silindi.'), findsOneWidget);
    expect(find.text('Havlu seti'), findsNothing);
    final row = await db.select(db.items).getSingle();
    expect(row.isDeleted, isTrue);
    expect(row.paidPrice, 18090);
  });

  testWidgets('opens the item form after visiting the categories tab', (
    tester,
  ) async {
    final db = await pumpTestApp(tester);

    // Both tabs stay alive with their own add button; their hero tags must
    // not clash when the form route is pushed.
    await tester.tap(find.text('Kategoriler').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eşyalar').last);
    await tester.pumpAndSettle();
    await addItem(tester, name: 'Ütü', category: 'Elektronik');

    expect(tester.takeException(), isNull);
    expect((await db.select(db.items).getSingle()).name, 'Ütü');
  });

  testWidgets('saves the item from the app bar button', (tester) async {
    final db = await pumpTestApp(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await fill(tester, 'item-name', 'Nevresim');
    await tester.tap(find.byKey(const ValueKey('item-save-top')));
    await tester.pumpAndSettle();

    expect((await db.select(db.items).getSingle()).name, 'Nevresim');
    expect(find.text('Nevresim'), findsOneWidget);
  });
}
