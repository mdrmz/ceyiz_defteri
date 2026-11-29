import 'package:ceyiz_defteri/core/shopping/link_opener.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('opens the chosen store search for the item', (tester) async {
    final opened = <Uri>[];
    await pumpTestApp(
      tester,
      overrides: [
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    await addItem(tester, name: 'Çaydanlık', category: 'Mutfak');
    await tester.tap(find.text('Çaydanlık'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('item-price-search')));
    await tester.pumpAndSettle();
    expect(find.text('"Çaydanlık" için fiyat karşılaştır'), findsOneWidget);
    expect(find.text('Akakçe'), findsOneWidget);
    expect(find.text('Hepsiburada'), findsOneWidget);

    await tester.tap(find.text('Cimri'));
    await tester.pumpAndSettle();
    expect(opened.single.host, 'www.cimri.com');
    expect(opened.single.queryParameters['q'], 'Çaydanlık');
    expect(find.text('Bağlantı açılamadı.'), findsNothing);
  });

  testWidgets('tells the user when the link cannot open', (tester) async {
    await pumpTestApp(
      tester,
      overrides: [linkOpenerProvider.overrideWithValue((uri) async => false)],
    );
    await addItem(tester, name: 'Yorgan', category: 'Tekstil');
    await tester.tap(find.text('Yorgan'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('item-price-search')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trendyol'));
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });
}
