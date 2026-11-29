import '../models/item_photo.dart';

/// Reads and writes item photos. The UI depends only on this interface, so
/// uploading to Firebase Storage (M5) can be added behind it.
abstract interface class PhotoRepository {
  /// Most photos an item can have.
  static const maxPhotosPerItem = 5;

  /// Non-deleted photos of an item, in the order they were added.
  Stream<List<ItemPhoto>> watchPhotos(String itemId);

  /// The first photo of each item in a space that has one, keyed by item id.
  Stream<Map<String, ItemPhoto>> watchCoverPhotos(String spaceId);

  /// Stores a copy of the file at [sourcePath] as a new photo of the item.
  /// Throws [PhotoLimitReachedException] when the item is full.
  Future<ItemPhoto> addPhoto(String itemId, String sourcePath);

  /// Soft deletes the photo and removes its local file.
  Future<void> deletePhoto(String id);
}

class PhotoLimitReachedException implements Exception {
  const PhotoLimitReachedException();
}
