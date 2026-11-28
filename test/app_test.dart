import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('starts on items tab and switches tabs', (tester) async {
    await pumpTestApp(tester);

    expect(find.textContaining('Henüz eşya eklemediniz.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Bütçe'));
    await tester.pumpAndSettle();
    expect(find.text('Bütçe özeti burada görünecek.'), findsOneWidget);

    await tester.tap(find.text('Paylaşım'));
    await tester.pumpAndSettle();
    expect(
      find.text('Eşinizle veya ailenizle ortak kullanım yakında.'),
      findsOneWidget,
    );
  });
}
