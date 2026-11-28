import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../drift/database_provider.dart';
import '../models/item.dart';
import '../models/item_category.dart';
import 'category_repository.dart';
import 'drift_category_repository.dart';
import 'drift_item_repository.dart';
import 'drift_space_repository.dart';
import 'item_repository.dart';
import 'space_repository.dart';

final spaceRepositoryProvider = Provider<SpaceRepository>(
  (ref) => DriftSpaceRepository(ref.watch(appDatabaseProvider)),
);

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(ref.watch(appDatabaseProvider)),
);

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DriftItemRepository(ref.watch(appDatabaseProvider)),
);

/// Id of the space the user is working in. Until sign-in (M5) this is the
/// local space, created with default categories on first launch.
final currentSpaceIdProvider = FutureProvider<String>((ref) {
  final l10n = lookupAppLocalizations(const Locale('tr'));
  return ref
      .watch(spaceRepositoryProvider)
      .ensureLocalSpace(
        name: l10n.localSpaceName,
        seeds: [
          (name: l10n.seedCategoryKitchen, icon: 'kitchen'),
          (name: l10n.seedCategoryBedroom, icon: 'bed'),
          (name: l10n.seedCategoryBathroom, icon: 'bathtub'),
          (name: l10n.seedCategoryLivingRoom, icon: 'weekend'),
          (name: l10n.seedCategoryElectronics, icon: 'tv'),
          (name: l10n.seedCategoryTextile, icon: 'checkroom'),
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
