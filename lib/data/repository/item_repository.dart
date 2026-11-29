import '../models/item.dart';

/// Reads and writes items. The UI depends only on this interface, so the
/// sync layer (M5) can be added behind it.
abstract interface class ItemRepository {
  /// Non-deleted items of a space, newest first.
  Stream<List<Item>> watchItems(String spaceId);

  /// The item with [id], or null when it does not exist or is deleted.
  Stream<Item?> watchItem(String id);

  Future<Item> createItem(String spaceId, ItemInput input);

  /// Creates all [inputs] in one transaction.
  Future<void> createItems(String spaceId, List<ItemInput> inputs);

  Future<void> updateItem(String id, ItemInput input);

  /// Marks the item as bought for [paidPrice] kuruş (null when unknown).
  Future<void> markBought(String id, {required int? paidPrice});

  /// Moves the item back to the shopping list. The paid price is kept so
  /// it is prefilled if the item is marked bought again.
  Future<void> markPlanned(String id);

  /// Soft deletes the item.
  Future<void> deleteItem(String id);
}
