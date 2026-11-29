import 'dart:io';

import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a version 1 database gains the sharing columns', () async {
    final dir = await Directory.systemTemp.createTemp('ceyiz_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/db.sqlite');

    // Build today's schema, then strip it back to version 1.
    final first = AppDatabase(NativeDatabase(file));
    await first
        .into(first.spaces)
        .insert(SpacesCompanion.insert(id: 's1', name: 'Çeyiz', ownerId: 'u'));
    await first.customStatement('ALTER TABLE spaces DROP COLUMN is_shared');
    await first.customStatement(
      'ALTER TABLE space_members DROP COLUMN display_name',
    );
    await first.customStatement('DROP TABLE local_settings');
    await first.customStatement('PRAGMA user_version = 1');
    await first.close();

    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final space = await db.select(db.spaces).getSingle();
    expect(space.isShared, isFalse);
    await db.writeSetting('k', 'v');
    expect(await db.readSetting('k'), 'v');
    await db
        .into(db.spaceMembers)
        .insert(
          SpaceMembersCompanion.insert(
            spaceId: 's1',
            userId: 'u',
            displayName: const Value('Ayşe'),
          ),
        );
    expect((await db.select(db.spaceMembers).getSingle()).displayName, 'Ayşe');
  });
}
