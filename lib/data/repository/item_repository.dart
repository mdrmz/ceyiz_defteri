import '../models/item.dart';

/// Reads and writes items. The UI depends only on this interface, so the
/// sync layer (M5) can be added behind it.
abstract interface class ItemRepository {
  /// Non-deleted items of a space, newest first.
  Stream<List<Item>> watchItems(String spaceId);

  /// The item with [id], or null when it does not exist or is deleted.
  Stream<Item?> watchItem(String id);

  Future<Item> createItem(String spaceId, ItemInput input);

  Future<void> updateItem(String id, ItemInput input);

  /// Soft deletes the item.
  Future<void> deleteItem(String id);
}
