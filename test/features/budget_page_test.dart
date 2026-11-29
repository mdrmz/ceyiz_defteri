import 'package:ceyiz_defteri/core/widgets/sandik_nav_bar.dart';
import 'package:ceyiz_defteri/core/widgets/ceyiz_components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

Future<void> openBudget(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(SandikNavBar),
      matching: find.text('Bütçe'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openItems(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(SandikNavBar),
      matching: find.text('Eşyalar'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> setBudget(WidgetTester tester, String amount) async {
  await tester.tap(find.byKey(const ValueKey('budget-edit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const ValueKey('budget-amount')), amount);
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
}

Future<void> markBought(WidgetTester tester, String name, String price) async {
  await tester.tap(
    find.descendant(
      of: find.widgetWithText(StitchedCard, name),
      matching: find.byType(HeartCheck),
    ),
  );
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('mark-bought-price')),
    price,
  );
  await tester.tap(find.text('Onayla'));
  await tester.pumpAndSettle();
}

String amountIn(WidgetTester tester, String label) {
  final row = find.ancestor(of: find.text(label), matching: find.byType(Row));
  final texts = tester
      .widgetList<Text>(
        find.descendant(of: row.first, matching: find.byType(Text)),
      )
      .map((t) => t.data)
      .toList();
  return texts.last!;
}

void main() {
  testWidgets('sets, edits and clears the total budget', (tester) async {
    final db = await pumpTestApp(tester);
    await openBudget(tester);
    expect(find.text('Bütçe belirlenmedi'), findsOneWidget);

    await setBudget(tester, '50.000');
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('budget-total'))).data,
      '₺50.000,00',
    );
    expect((await db.select(db.budgets).getSingle()).totalAmount, 5000000);
    expect(find.text('Bütçe kaydedildi.'), findsOneWidget);

    await setBudget(tester, 'abc');
    expect(
      find.text('Geçerli bir tutar girin, örneğin 1.250,50.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    await setBudget(tester, '0');
    expect(find.text('Bütçe belirlenmedi'), findsOneWidget);
  });

  testWidgets('summarises spending overall and per category', (tester) async {
    await pumpTestApp(tester);
    await addItem(tester, name: 'Tencere', category: 'Mutfak', planned: '3000');
    await addItem(tester, name: 'Tabak', category: 'Mutfak', planned: '2000');
    await addItem(tester, name: 'Bornoz', category: 'Banyo', planned: '1000');
    await markBought(tester, 'Tencere', '2800');

    await openBudget(tester);
    await setBudget(tester, '10000');

    expect(amountIn(tester, 'Harcanan'), '₺2.800,00');
    expect(amountIn(tester, 'Kalan'), '₺7.200,00');
    expect(amountIn(tester, 'Planlanan toplam'), '₺6.000,00');
    expect(amountIn(tester, 'Alınacakların tutarı'), '₺3.000,00');
    expect(amountIn(tester, 'Tahmini toplam'), '₺5.800,00');
    expect(find.byKey(const ValueKey('budget-warning')), findsNothing);

    // Only categories with items are listed.
    await tester.scrollUntilVisible(find.text('1/2 alındı'), 200);
    expect(find.text('1/2 alındı'), findsOneWidget);
    expect(find.text('Ödenen ₺2.800,00 · Planlanan ₺5.000,00'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('0/1 alındı'), 200);
    expect(find.text('0/1 alındı'), findsOneWidget);
    expect(find.text('Ödenen ₺0,00 · Planlanan ₺1.000,00'), findsOneWidget);
    expect(find.text('Salon'), findsNothing);
  });

  testWidgets('warns when spending goes over budget', (tester) async {
    await pumpTestApp(tester);
    await addItem(tester, name: 'Buzdolabı', category: 'Elektronik');
    await addItem(
      tester,
      name: 'Fırın',
      category: 'Elektronik',
      planned: '500',
    );
    await openBudget(tester);
    await setBudget(tester, '1000');

    await openItems(tester);
    await markBought(tester, 'Buzdolabı', '800');
    await openBudget(tester);
    expect(
      find.text('Alınacaklarla birlikte bütçe ₺300,00 aşılacak.'),
      findsOneWidget,
    );

    await openItems(tester);
    await markBought(tester, 'Fırın', '400');
    await openBudget(tester);
    expect(find.text('Bütçeyi ₺200,00 aştınız.'), findsOneWidget);
    expect(amountIn(tester, 'Aşılan'), '₺200,00');
  });
}
