import 'item.dart';
import 'item_category.dart';

/// Totals of a group of items. Amounts are in kuruş and prices are line
/// totals, so they are not multiplied by quantity.
class ItemTotals {
  const ItemTotals({
    this.planned = 0,
    this.spent = 0,
    this.plannedRemaining = 0,
    this.itemCount = 0,
    this.boughtCount = 0,
  });

  /// Sum of planned prices of every item.
  final int planned;

  /// Sum of paid prices of bought items.
  final int spent;

  /// Sum of planned prices of items that are not bought yet.
  final int plannedRemaining;

  final int itemCount;
  final int boughtCount;

  /// Spent so far plus what the remaining items are planned to cost.
  int get expectedTotal => spent + plannedRemaining;

  ItemTotals add(Item item) {
    final bought = item.status == ItemStatus.bought;
    return ItemTotals(
      planned: planned + (item.plannedPrice ?? 0),
      spent: spent + (bought ? item.paidPrice ?? 0 : 0),
      plannedRemaining:
          plannedRemaining + (bought ? 0 : item.plannedPrice ?? 0),
      itemCount: itemCount + 1,
      boughtCount: boughtCount + (bought ? 1 : 0),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ItemTotals &&
      other.planned == planned &&
      other.spent == spent &&
      other.plannedRemaining == plannedRemaining &&
      other.itemCount == itemCount &&
      other.boughtCount == boughtCount;

  @override
  int get hashCode =>
      Object.hash(planned, spent, plannedRemaining, itemCount, boughtCount);

  @override
  String toString() =>
      'ItemTotals(planned: $planned, spent: $spent, '
      'plannedRemaining: $plannedRemaining, items: $boughtCount/$itemCount)';
}

/// Totals of one category.
typedef CategoryTotals = ({ItemCategory category, ItemTotals totals});

/// Budget overview of a space.
class BudgetSummary {
  const BudgetSummary({
    required this.totalBudget,
    required this.totals,
    required this.byCategory,
  });

  /// Builds the summary of [items], grouped in the order of [categories].
  /// Items whose category is not in [categories] are left out.
  factory BudgetSummary.from({
    required int totalBudget,
    required List<ItemCategory> categories,
    required List<Item> items,
  }) {
    final perCategory = {for (final c in categories) c.id: const ItemTotals()};
    var totals = const ItemTotals();
    for (final item in items) {
      final current = perCategory[item.categoryId];
      if (current == null) continue;
      perCategory[item.categoryId] = current.add(item);
      totals = totals.add(item);
    }
    return BudgetSummary(
      totalBudget: totalBudget,
      totals: totals,
      byCategory: [
        for (final c in categories) (category: c, totals: perCategory[c.id]!),
      ],
    );
  }

  /// Total budget in kuruş; 0 means no budget is set.
  final int totalBudget;
  final ItemTotals totals;
  final List<CategoryTotals> byCategory;

  bool get hasBudget => totalBudget > 0;

  /// Budget left after what is spent. Negative when over budget.
  int get remaining => totalBudget - totals.spent;

  bool get isOverBudget => hasBudget && totals.spent > totalBudget;

  /// Whether the expected total is above the budget.
  bool get isExpectedOverBudget =>
      hasBudget && totals.expectedTotal > totalBudget;
}
