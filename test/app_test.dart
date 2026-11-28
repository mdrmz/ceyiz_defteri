import 'package:ceyiz_defteri/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('starts on items tab and switches tabs', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: CeyizApp()));
    await tester.pumpAndSettle();

    expect(find.text('Henüz eşya eklemediniz.'), findsOneWidget);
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
