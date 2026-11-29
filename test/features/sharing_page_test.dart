import 'package:ceyiz_defteri/core/shopping/link_opener.dart';
import 'package:ceyiz_defteri/data/models/app_user.dart';
import 'package:ceyiz_defteri/data/repository/providers.dart';
import 'package:ceyiz_defteri/data/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_cloud.dart';
import '../helpers/test_app.dart';

const ayse = AppUser(id: 'ayse', displayName: 'Ayşe Yılmaz', email: 'a@x.com');

void main() {
  late FakeCloud cloud;
  late FakeAuthRepository auth;
  late List<Uri> opened;

  setUp(() {
    cloud = FakeCloud();
    auth = FakeAuthRepository(nextUser: ayse);
    opened = [];
  });

  Future<void> openSharing(WidgetTester tester, {bool ready = true}) async {
    await pumpTestApp(
      tester,
      overrides: [
        cloudReadyProvider.overrideWithValue(ready),
        authRepositoryProvider.overrideWithValue(auth),
        remoteStoreProvider.overrideWithValue(FakeCloudClient(cloud, 'ayse')),
        linkOpenerProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
      ],
    );
    await tester.tap(find.text('Paylaşım'));
    await tester.pumpAndSettle();
  }

  testWidgets('says sharing is off when Firebase is not set up', (
    tester,
  ) async {
    await openSharing(tester, ready: false);
    expect(find.text('Paylaşım bu sürümde henüz açık değil.'), findsOneWidget);
    expect(find.text('Google ile giriş yap'), findsNothing);
  });

  testWidgets('signs in, makes an invite code and sends it', (tester) async {
    await openSharing(tester);
    await tester.tap(find.text('Google ile giriş yap'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Davet kodu oluştur'));
    await tester.pumpAndSettle();

    final code = cloud.invites.keys.single;
    final shown = '${code.substring(0, 3)}-${code.substring(3)}';
    expect(find.text(shown), findsOneWidget);
    expect(find.textContaining('tarihine kadar geçerli'), findsOneWidget);
    expect(find.text('Ayşe Yılmaz (sen)'), findsOneWidget);

    await tester.ensureVisible(find.text('WhatsApp ile gönder'));
    await tester.tap(find.text('WhatsApp ile gönder'));
    await tester.pumpAndSettle();
    expect(opened.single.host, 'wa.me');
    expect(opened.single.queryParameters['text'], contains(shown));
  });

  testWidgets('joins a list with a code', (tester) async {
    cloud.spaces['s-mehmet'] = const RemoteSpace(
      id: 's-mehmet',
      name: 'Bizim çeyiz',
      ownerId: 'mehmet',
      memberIds: ['mehmet'],
    );
    cloud.invites['KX729P'] = RemoteInvite(
      code: 'KX729P',
      spaceId: 's-mehmet',
      createdBy: 'mehmet',
      expiresAt: DateTime.now().add(const Duration(days: 3)),
    );
    cloud.actingAs = 'mehmet';
    await cloud.upsertDocs('s-mehmet', 'members', [
      (
        id: 'mehmet',
        data: {
          'displayName': 'Mehmet Durmaz',
          'joinedAt': 0,
          'isDeleted': false,
          'updatedAt': 1,
        },
      ),
    ]);
    auth = FakeAuthRepository(user: ayse);
    await openSharing(tester);

    await tester.tap(find.text('Davet koduyla katıl'));
    await tester.pumpAndSettle();
    final join = find.widgetWithText(FilledButton, 'Katıl');
    expect(tester.widget<FilledButton>(join).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'kx7-29p');
    await tester.pump();
    await tester.tap(join);
    await tester.pumpAndSettle();

    expect(find.text('Ortak listeye katıldın'), findsOneWidget);
    expect(find.text('Sandığınız ortak'), findsOneWidget);
    expect(find.text('Mehmet'), findsOneWidget);
    expect(find.text('Mehmet Durmaz'), findsOneWidget);
    expect(find.text('Ortak listeden ayrıl'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a wrong code shows a clear message', (tester) async {
    auth = FakeAuthRepository(user: ayse);
    await openSharing(tester);
    await tester.tap(find.text('Davet koduyla katıl'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'AAAAAA');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Katıl'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu kod geçerli değil. Harfleri kontrol edip tekrar dene.'),
      findsOneWidget,
    );
  });
}
