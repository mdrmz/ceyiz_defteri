import 'package:ceyiz_defteri/core/widgets/sandik_nav_bar.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  testWidgets('starts on items tab and switches tabs', (tester) async {
    await pumpTestApp(tester);

    expect(find.textContaining('Henüz eşya eklemediniz.'), findsOneWidget);
    expect(find.byType(SandikNavBar), findsOneWidget);

    await tester.tap(find.text('Bütçe'));
    await tester.pumpAndSettle();
    expect(find.text('Bütçe belirlenmedi'), findsOneWidget);

    await tester.tap(find.text('Paylaşım'));
    await tester.pumpAndSettle();
    expect(
      find.text('Eşinizle veya ailenizle ortak kullanım yakında.'),
      findsOneWidget,
    );
  });
}
