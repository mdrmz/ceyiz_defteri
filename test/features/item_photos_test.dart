import 'package:ceyiz_defteri/data/photos/photo_picker.dart';
import 'package:ceyiz_defteri/data/repository/photo_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_photos.dart';
import '../helpers/item_helpers.dart';
import '../helpers/test_app.dart';

final addTile = find.byKey(const ValueKey('item-photo-add'));

Future<void> openItem(WidgetTester tester, String name) async {
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

Future<void> addFrom(WidgetTester tester, String sourceLabel) async {
  await tester.tap(addTile);
  await tester.pumpAndSettle();
  await tester.tap(find.text(sourceLabel));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('adds photos from camera and gallery on the detail page', (
    tester,
  ) async {
    final picker = FakePhotoPicker();
    final storage = FakePhotoStorage();
    final db = await pumpTestApp(
      tester,
      photoPicker: picker,
      photoStorage: storage,
    );
    await addItem(tester, name: 'Ütü', category: 'Elektronik');
    await openItem(tester, 'Ütü');
    expect(find.text('Henüz fotoğraf yok.'), findsOneWidget);

    await addFrom(tester, 'Kamerayla çek');
    await addFrom(tester, 'Galeriden seç');

    expect(picker.sources, [PhotoSource.camera, PhotoSource.gallery]);
    final rows = await db.select(db.itemPhotos).get();
    expect(rows.map((r) => r.localPath), ['/photos/1.jpg', '/photos/2.jpg']);
    for (final row in rows) {
      expect(find.byKey(ValueKey('item-photo-${row.id}')), findsOneWidget);
    }
    expect(find.text('Henüz fotoğraf yok.'), findsNothing);

    // The list shows the first photo next to the item.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final itemId = (await db.select(db.items).getSingle()).id;
    expect(find.byKey(ValueKey('item-cover-$itemId')), findsOneWidget);
  });

  testWidgets('cancelling the sheet or the picker adds nothing', (
    tester,
  ) async {
    final picker = FakePhotoPicker()..results.add(null);
    final db = await pumpTestApp(tester, photoPicker: picker);
    await addItem(tester, name: 'Nevresim', category: 'Tekstil');
    await openItem(tester, 'Nevresim');

    await addFrom(tester, 'Galeriden seç');
    await tester.tap(addTile);
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(picker.sources, [PhotoSource.gallery]);
    expect(await db.select(db.itemPhotos).get(), isEmpty);
  });

  testWidgets('a picker error shows a message', (tester) async {
    final picker = FakePhotoPicker()
      ..results.add(PlatformException(code: 'camera_access_denied'));
    final db = await pumpTestApp(tester, photoPicker: picker);
    await addItem(tester, name: 'Havlu', category: 'Tekstil');
    await openItem(tester, 'Havlu');

    await addFrom(tester, 'Kamerayla çek');

    expect(find.text('Fotoğraf eklenemedi.'), findsOneWidget);
    expect(await db.select(db.itemPhotos).get(), isEmpty);
  });

  testWidgets('the add tile disappears at the photo limit', (tester) async {
    await pumpTestApp(tester);
    await addItem(tester, name: 'Tabak seti', category: 'Mutfak');
    await openItem(tester, 'Tabak seti');

    for (var i = 0; i < PhotoRepository.maxPhotosPerItem; i++) {
      await addFrom(tester, 'Galeriden seç');
    }

    expect(addTile, findsNothing);
  });

  testWidgets('opens a photo full screen and deletes it', (tester) async {
    final storage = FakePhotoStorage();
    final db = await pumpTestApp(tester, photoStorage: storage);
    await addItem(tester, name: 'Halı', category: 'Tekstil');
    await openItem(tester, 'Halı');
    await addFrom(tester, 'Galeriden seç');
    await addFrom(tester, 'Galeriden seç');
    final rows = await db.select(db.itemPhotos).get();

    await tester.tap(find.byKey(ValueKey('item-photo-${rows[1].id}')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Fotoğraf silinsin mi?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 1'), findsOneWidget);
    expect(storage.deleted, ['/photos/2.jpg']);

    // Deleting the last photo returns to the item.
    await tester.tap(find.byTooltip('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text('Eşya detayı'), findsOneWidget);
    expect(find.text('Henüz fotoğraf yok.'), findsOneWidget);
    expect(storage.files, isEmpty);
  });
}
