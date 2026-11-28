import 'item_status.dart';

export 'item_status.dart';

/// A trousseau item. Prices are in kuruş (1 TL = 100 kuruş).
class Item {
  const Item({
    required this.id,
    required this.spaceId,
    required this.categoryId,
    required this.name,
    required this.quantity,
    required this.plannedPrice,
    required this.paidPrice,
    required this.status,
    required this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String spaceId;
  final String categoryId;
  final String name;
  final int quantity;
  final int? plannedPrice;
  final int? paidPrice;
  final ItemStatus status;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is Item &&
      other.id == id &&
      other.spaceId == spaceId &&
      other.categoryId == categoryId &&
      other.name == name &&
      other.quantity == quantity &&
      other.plannedPrice == plannedPrice &&
      other.paidPrice == paidPrice &&
      other.status == status &&
      other.note == note &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    spaceId,
    categoryId,
    name,
    quantity,
    plannedPrice,
    paidPrice,
    status,
    note,
    createdAt,
    updatedAt,
  );
}

/// The editable fields of an item, used when creating or updating one.
class ItemInput {
  const ItemInput({
    required this.categoryId,
    required this.name,
    this.quantity = 1,
    this.plannedPrice,
    this.paidPrice,
    this.note,
  });

  final String categoryId;
  final String name;
  final int quantity;
  final int? plannedPrice;
  final int? paidPrice;
  final String? note;
}
