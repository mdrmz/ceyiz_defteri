import 'package:ceyiz_defteri/app.dart';
import 'package:ceyiz_defteri/data/drift/app_database.dart';
import 'package:ceyiz_defteri/data/drift/database_provider.dart';
import 'package:ceyiz_defteri/data/photos/photo_picker.dart';
import 'package:ceyiz_defteri/data/photos/photo_storage.dart';
import 'package:ceyiz_defteri/data/repository/providers.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_photos.dart';

/// Pumps the whole app on an in-memory database and returns the database.
/// The list starts empty unless [seedStarterItems] is true. Photos use
/// in-memory fakes unless [photoPicker] or [photoStorage] are given.
Future<AppDatabase> pumpTestApp(
  WidgetTester tester, {
  bool seedStarterItems = false,
  PhotoPicker? photoPicker,
  PhotoStorage? photoStorage,
  List<Override> overrides = const [],
}) async {
  // Taller than the default 800x600 so detail pages fit without scrolling.
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(() async {
    // Unmount the app first so stream subscriptions are cancelled.
    await tester.pumpWidget(const SizedBox.shrink());
    await db.close();
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        seedStarterItemsProvider.overrideWithValue(seedStarterItems),
        photoPickerProvider.overrideWithValue(photoPicker ?? FakePhotoPicker()),
        photoStorageProvider.overrideWithValue(
          photoStorage ?? FakePhotoStorage(),
        ),
        ...overrides,
      ],
      child: const CeyizApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}
