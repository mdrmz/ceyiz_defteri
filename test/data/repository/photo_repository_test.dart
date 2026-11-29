import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:ceyiz_defteri/data/models/item.dart';
import 'package:ceyiz_defteri/data/repository/drift_category_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_item_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_photo_repository.dart';
import 'package:ceyiz_defteri/data/repository/drift_space_repository.dart';
import 'package:ceyiz_defteri/data/repository/photo_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_photos.dart';

void main() {
  late AppDatabase db;
  late FakePhotoStorage storage;
  late DriftCategoryRepository categories;
  late DriftItemRepository items;
  late DriftPhotoRepository photos;
  late String spaceId;
  late String kitchenId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    storage = FakePhotoStorage();
    categories = DriftCategoryRepository(db, photoStorage: storage);
    items = DriftItemRepository(db, photoStorage: storage);
    photos = DriftPhotoRepository(db, storage);
    spaceId = await DriftSpaceRepository(db).ensureLocalSpace(
      name: 'Çeyizim',
      seeds: [(name: 'Mutfak', icon: 'kitchen', items: [])],
    );
    kitchenId = (await categories.watchCategories(spaceId).first).single.id;
  });

  tearDown(() => db.close());

  Future<String> newItem(String name) async => (await items.createItem(
    spaceId,
    ItemInput(categoryId: kitchenId, name: name),
  )).id;

  test('adds photos in order, copied into storage', () async {
    final itemId = await newItem('Tencere seti');

    final first = await photos.addPhoto(itemId, '/cache/a.jpg');
    final second = await photos.addPhoto(itemId, '/cache/b.jpg');

    final list = await photos.watchPhotos(itemId).first;
    expect(list.map((p) => p.id), [first.id, second.id]);
    expect(list.map((p) => p.sortOrder), [0, 1]);
    expect(list.map((p) => p.localPath), ['/photos/1.jpg', '/photos/2.jpg']);
    expect(storage.files, {'/photos/1.jpg', '/photos/2.jpg'});
  });

  test('refuses more than the photo limit per item', () async {
    final itemId = await newItem('Tabak');
    for (var i = 0; i < PhotoRepository.maxPhotosPerItem; i++) {
      await photos.addPhoto(itemId, '/cache/$i.jpg');
    }

    await expectLater(
      photos.addPhoto(itemId, '/cache/extra.jpg'),
      throwsA(isA<PhotoLimitReachedException>()),
    );
    expect(storage.files, hasLength(PhotoRepository.maxPhotosPerItem));
  });

  test('deleting a photo soft deletes it and removes the file', () async {
    final itemId = await newItem('Bardak');
    final photo = await photos.addPhoto(itemId, '/cache/a.jpg');

    await photos.deletePhoto(photo.id);

    expect(await photos.watchPhotos(itemId).first, isEmpty);
    final row = await db.select(db.itemPhotos).getSingle();
    expect(row.isDeleted, isTrue);
    expect(storage.deleted, ['/photos/1.jpg']);
  });

  test('a deleted photo frees a slot under the limit', () async {
    final itemId = await newItem('Çatal');
    final added = [
      for (var i = 0; i < PhotoRepository.maxPhotosPerItem; i++)
        await photos.addPhoto(itemId, '/cache/$i.jpg'),
    ];
    await photos.deletePhoto(added.first.id);

    await photos.addPhoto(itemId, '/cache/new.jpg');
    final list = await photos.watchPhotos(itemId).first;
    expect(list, hasLength(PhotoRepository.maxPhotosPerItem));
    expect(list.last.sortOrder, PhotoRepository.maxPhotosPerItem);
  });

  test('cover photos are the first photo of each item', () async {
    final pot = await newItem('Tencere');
    final pan = await newItem('Tava');
    await newItem('Kaşık');
    final potCover = await photos.addPhoto(pot, '/cache/a.jpg');
    await photos.addPhoto(pot, '/cache/b.jpg');
    final panCover = await photos.addPhoto(pan, '/cache/c.jpg');

    final covers = await photos.watchCoverPhotos(spaceId).first;
    expect(covers, {pot: potCover, pan: panCover});
  });

  test('deleting an item deletes its photos and files', () async {
    final itemId = await newItem('Çaydanlık');
    final otherId = await newItem('Demlik');
    await photos.addPhoto(itemId, '/cache/a.jpg');
    await photos.addPhoto(itemId, '/cache/b.jpg');
    await photos.addPhoto(otherId, '/cache/c.jpg');

    await items.deleteItem(itemId);

    expect(await photos.watchPhotos(itemId).first, isEmpty);
    expect(
      storage.deleted,
      unorderedEquals(['/photos/1.jpg', '/photos/2.jpg']),
    );
    expect(await photos.watchPhotos(otherId).first, hasLength(1));
    expect((await photos.watchCoverPhotos(spaceId).first).keys, [otherId]);
  });

  test('deleting a category deletes the photos of its items', () async {
    final itemId = await newItem('Cezve');
    await photos.addPhoto(itemId, '/cache/a.jpg');

    await categories.deleteCategory(kitchenId);

    final rows = await db.select(db.itemPhotos).get();
    expect(rows.single.isDeleted, isTrue);
    expect(storage.deleted, ['/photos/1.jpg']);
  });
}
