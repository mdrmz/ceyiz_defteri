/// A photo of an item. [localPath] is the compressed copy on this device;
/// [remoteUrl] is filled once it is uploaded (M5).
class ItemPhoto {
  const ItemPhoto({
    required this.id,
    required this.itemId,
    required this.localPath,
    required this.remoteUrl,
    required this.sortOrder,
    required this.createdAt,
  });

  final String id;
  final String itemId;
  final String? localPath;
  final String? remoteUrl;
  final int sortOrder;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is ItemPhoto &&
      other.id == id &&
      other.itemId == itemId &&
      other.localPath == localPath &&
      other.remoteUrl == remoteUrl &&
      other.sortOrder == sortOrder &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, itemId, localPath, remoteUrl, sortOrder, createdAt);
}
