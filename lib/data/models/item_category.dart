/// A category that groups items, such as "Mutfak" or "Banyo".
///
/// Named `ItemCategory` to avoid clashing with Flutter's `Category`
/// annotation.
class ItemCategory {
  const ItemCategory({
    required this.id,
    required this.spaceId,
    required this.name,
    required this.icon,
    required this.sortOrder,
    required this.updatedAt,
  });

  final String id;
  final String spaceId;
  final String name;

  /// Key of an icon from `CategoryIcons`.
  final String icon;
  final int sortOrder;
  final DateTime updatedAt;

  ItemCategory copyWith({String? name, String? icon, int? sortOrder}) {
    return ItemCategory(
      id: id,
      spaceId: spaceId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ItemCategory &&
      other.id == id &&
      other.spaceId == spaceId &&
      other.name == name &&
      other.icon == icon &&
      other.sortOrder == sortOrder &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode =>
      Object.hash(id, spaceId, name, icon, sortOrder, updatedAt);
}
