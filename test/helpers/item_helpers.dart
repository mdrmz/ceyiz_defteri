import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> fill(WidgetTester tester, String key, String text) =>
    tester.enterText(find.byKey(ValueKey(key)), text);

Future<void> addItem(
  WidgetTester tester, {
  required String name,
  String? category,
  String quantity = '1',
  String planned = '',
}) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();
  await fill(tester, 'item-name', name);
  if (category != null) {
    await tester.tap(find.byKey(const ValueKey('item-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(category).last);
    await tester.pumpAndSettle();
  }
  await fill(tester, 'item-quantity', quantity);
  await fill(tester, 'item-planned-price', planned);
  await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
  await tester.pumpAndSettle();
}
