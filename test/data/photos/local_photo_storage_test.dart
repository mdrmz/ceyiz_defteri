import 'dart:io';

import 'package:ceyiz_defteri/data/photos/photo_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temp;

  setUp(() async => temp = await Directory.systemTemp.createTemp('photos'));
  tearDown(() => temp.delete(recursive: true));

  test('copies a picked file into the photo folder and deletes it', () async {
    final storage = LocalPhotoStorage(baseDirectory: () async => temp);
    final source = File('${temp.path}/picked.png')..writeAsBytesSync([1, 2]);

    final path = await storage.save(source.path);

    expect(path, startsWith('${temp.path}/photos/'));
    expect(path, endsWith('.png'));
    expect(File(path).readAsBytesSync(), [1, 2]);

    // The cache copy may be cleared by the system; ours stays.
    source.deleteSync();
    expect(File(path).existsSync(), isTrue);

    await storage.delete(path);
    expect(File(path).existsSync(), isFalse);
    // Deleting a missing file is not an error.
    await storage.delete(path);
  });
}
