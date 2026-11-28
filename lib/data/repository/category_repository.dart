import '../models/item_category.dart';

/// Reads and writes categories. The UI depends only on this interface, so
/// the sync layer (M5) can be added behind it.
abstract interface class CategoryRepository {
  /// Non-deleted categories of a space, ordered by `sortOrder`.
  Stream<List<ItemCategory>> watchCategories(String spaceId);

  Future<ItemCategory> createCategory({
    required String spaceId,
    required String name,
    required String icon,
  });

  Future<void> updateCategory(
    String id, {
    required String name,
    required String icon,
  });

  /// Saves the given order. `orderedIds` holds every category of the space.
  Future<void> reorderCategories(List<String> orderedIds);

  /// Soft deletes the category and every item in it.
  Future<void> deleteCategory(String id);
}
