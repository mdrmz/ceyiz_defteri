import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../drift/database_provider.dart';
import '../models/budget_summary.dart';
import '../models/item.dart';
import '../models/item_category.dart';
import '../models/item_photo.dart';
import '../photos/photo_picker.dart';
import '../photos/photo_storage.dart';
import '../templates/starter_list.dart';
import 'budget_repository.dart';
import 'category_repository.dart';
import 'drift_budget_repository.dart';
import 'drift_category_repository.dart';
import 'drift_item_repository.dart';
import 'drift_photo_repository.dart';
import 'drift_space_repository.dart';
import 'item_repository.dart';
import 'photo_repository.dart';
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

/// Id of the space the user is working in. Until sign-in (M5) this is the
/// local space, created on first launch with the default categories and,
/// unless [seedStarterItemsProvider] is false, their starter items.
final currentSpaceIdProvider = FutureProvider<String>((ref) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  final withItems = ref.watch(seedStarterItemsProvider);
  return ref
      .watch(spaceRepositoryProvider)
      .ensureLocalSpace(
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
