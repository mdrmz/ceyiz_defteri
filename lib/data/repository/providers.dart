import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../drift/database_provider.dart';
import '../firebase/firebase_auth_repository.dart';
import '../firebase/firestore_remote_store.dart';
import '../models/app_user.dart';
import '../models/budget_summary.dart';
import '../models/item.dart';
import '../models/item_category.dart';
import '../models/item_photo.dart';
import '../models/space_sharing.dart';
import '../photos/photo_picker.dart';
import '../photos/photo_storage.dart';
import '../sync/remote_store.dart';
import '../sync/sync_engine.dart';
import '../templates/starter_list.dart';
import 'auth_repository.dart';
import 'budget_repository.dart';
import 'category_repository.dart';
import 'cloud_sharing_repository.dart';
import 'drift_budget_repository.dart';
import 'drift_category_repository.dart';
import 'drift_item_repository.dart';
import 'drift_photo_repository.dart';
import 'drift_space_repository.dart';
import 'item_repository.dart';
import 'photo_repository.dart';
import 'sharing_repository.dart';
import 'space_repository.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>(
  (ref) => DriftSpaceRepository(ref.watch(appDatabaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(
    ref.watch(appDatabaseProvider),
    photoStorage: ref.watch(photoStorageProvider),
  ),
);

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DriftItemRepository(
    ref.watch(appDatabaseProvider),
    photoStorage: ref.watch(photoStorageProvider),
  ),
);

/// Where photo files are kept. Tests override it with a temporary folder.
final photoStorageProvider = Provider<PhotoStorage>(
  (ref) => LocalPhotoStorage(),
);

/// Takes or picks photos. Tests override it with a fake.
final photoPickerProvider = Provider<PhotoPicker>((ref) => SystemPhotoPicker());

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) => DriftPhotoRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(photoStorageProvider),
  ),
);

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(ref.watch(appDatabaseProvider)),
);

/// Whether a new space starts with the starter list's items. Tests
/// override it to start from an empty list.
final seedStarterItemsProvider = Provider<bool>((ref) => true);

/// Id of the space the screens show: the space joined with an invite code
/// when one is selected, otherwise the home space. The home space is
/// created on first launch with the default categories and, unless
/// [seedStarterItemsProvider] is false, their starter items.
final currentSpaceIdProvider = StreamProvider<String>((ref) async* {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final withItems = ref.watch(seedStarterItemsProvider);
  final spaces = ref.watch(spaceRepositoryProvider);
  final homeId = await spaces.ensureLocalSpace(
    name: l10n.localSpaceName,
    seeds: [
      for (final category in starterCategories)
        (
          name: category.name(l10n),
          icon: category.icon,
          items: [
            if (withItems)
              for (final item in category.items)
                (name: item.name(l10n), quantity: item.quantity),
          ],
        ),
    ],
  );
  yield* spaces.watchSelectedSpaceId().map((id) => id ?? homeId).distinct();
});

/// Whether Firebase started. `main` overrides it; without
/// `google-services.json` it stays false and the app works offline only.
final cloudReadyProvider = Provider<bool>((ref) => false);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(cloudReadyProvider)
      ? FirebaseAuthRepository(FirebaseAuth.instance, GoogleSignIn.instance)
      : const UnavailableAuthRepository(),
);

final remoteStoreProvider = Provider<RemoteStore>(
  (ref) => ref.watch(cloudReadyProvider)
      ? FirestoreRemoteStore(FirebaseFirestore.instance)
      : const UnavailableRemoteStore(),
);

/// The signed-in user, or null.
final currentUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);

final sharingRepositoryProvider = Provider<SharingRepository>(
  (ref) => CloudSharingRepository(
    database: ref.watch(appDatabaseProvider),
    remote: ref.watch(remoteStoreProvider),
    auth: ref.watch(authRepositoryProvider),
    spaces: ref.watch(spaceRepositoryProvider),
    isAvailable: ref.watch(cloudReadyProvider),
  ),
);

/// Sharing state and members of the current space.
final spaceSharingProvider = StreamProvider<SpaceSharing>((ref) async* {
  final spaceId = await ref.watch(currentSpaceIdProvider.future);
  yield* ref.watch(spaceRepositoryProvider).watchSharing(spaceId);
});

/// Syncs the current space while it is shared and its member is signed
/// in. The app keeps this provider alive; null means nothing is synced.
final syncEngineProvider = Provider<SyncEngine?>((ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  final spaceId = ref.watch(currentSpaceIdProvider.select((s) => s.value));
  final canSync = ref.watch(
    spaceSharingProvider.select(
      (s) =>
          s.value != null &&
          s.value!.isShared &&
          s.value!.spaceId == spaceId &&
          s.value!.members.any((m) => m.userId == userId),
    ),
  );
  if (userId == null || spaceId == null || !canSync) return null;
  final engine = SyncEngine(
    database: ref.watch(appDatabaseProvider),
    remote: ref.watch(remoteStoreProvider),
    spaceId: spaceId,
  );
  engine.start();
  ref.onDispose(engine.stop);
  return engine;
});

final categoriesProvider = StreamProvider<List<ItemCategory>>((ref) async* {
  final spaceId = await ref.watch(currentSpaceIdProvider.future);
  yield* ref.watch(categoryRepositoryProvider).watchCategories(spaceId);
});

final itemsProvider = StreamProvider<List<Item>>((ref) async* {
  final spaceId = await ref.watch(currentSpaceIdProvider.future);
  yield* ref.watch(itemRepositoryProvider).watchItems(spaceId);
});

final itemProvider = StreamProvider.autoDispose.family<Item?, String>(
  (ref, id) => ref.watch(itemRepositoryProvider).watchItem(id),
);

final itemPhotosProvider = StreamProvider.autoDispose
    .family<List<ItemPhoto>, String>(
      (ref, itemId) => ref.watch(photoRepositoryProvider).watchPhotos(itemId),
    );

/// The first photo of each item in the current space, keyed by item id.
final coverPhotosProvider = StreamProvider<Map<String, ItemPhoto>>((
  ref,
) async* {
  final spaceId = await ref.watch(currentSpaceIdProvider.future);
  yield* ref.watch(photoRepositoryProvider).watchCoverPhotos(spaceId);
});

/// Number of non-deleted items in each category, keyed by category id.
final itemCountsProvider = Provider<AsyncValue<Map<String, int>>>((ref) {
  return ref.watch(itemsProvider).whenData((items) {
    final counts = <String, int>{};
    for (final item in items) {
      counts.update(item.categoryId, (c) => c + 1, ifAbsent: () => 1);
    }
    return counts;
  });
});

/// Total budget of the current space in kuruş; 0 when none is set.
final totalBudgetProvider = StreamProvider<int>((ref) async* {
  final spaceId = await ref.watch(currentSpaceIdProvider.future);
  yield* ref.watch(budgetRepositoryProvider).watchTotalBudget(spaceId);
});

/// Budget overview of the current space, recomputed when the budget,
/// categories or items change.
final budgetSummaryProvider = Provider<AsyncValue<BudgetSummary>>((ref) {
  final budget = ref.watch(totalBudgetProvider);
  final categories = ref.watch(categoriesProvider);
  final items = ref.watch(itemsProvider);
  return switch ((budget, categories, items)) {
    (AsyncError(:final error, :final stackTrace), _, _) ||
    (_, AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    (
      AsyncData(value: final budget),
      AsyncData(value: final categories),
      AsyncData(value: final items),
    ) =>
      AsyncData(
        BudgetSummary.from(
          totalBudget: budget,
          categories: categories,
          items: items,
        ),
      ),
    _ => const AsyncLoading(),
  };
});
