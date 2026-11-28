import 'package:ceyiz_defteri/data/models/budget_summary.dart';
import 'package:ceyiz_defteri/data/models/item.dart';
import 'package:ceyiz_defteri/data/models/item_category.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime(2026, 11, 28);

ItemCategory category(String id, int order) => ItemCategory(
  id: id,
  spaceId: 's',
  name: id,
  icon: 'category',
  sortOrder: order,
  updatedAt: _date,
);

Item item(
  String categoryId, {
  int? planned,
  int? paid,
  ItemStatus status = ItemStatus.planned,
}) => Item(
  id: '$categoryId-$planned-$paid-${status.name}',
  spaceId: 's',
  categoryId: categoryId,
  name: 'x',
  quantity: 3,
  plannedPrice: planned,
  paidPrice: paid,
  status: status,
  note: null,
  createdAt: _date,
  updatedAt: _date,
);

void main() {
  final kitchen = category('kitchen', 0);
  final bath = category('bath', 1);
  final bedroom = category('bedroom', 2);

  test('sums planned, spent and remaining per category and overall', () {
    final summary = BudgetSummary.from(
      totalBudget: 100000,
      categories: [kitchen, bath, bedroom],
      items: [
        item('kitchen', planned: 30000, paid: 28000, status: ItemStatus.bought),
        item('kitchen', planned: 20000),
        // A planned item with an old paid price does not count as spent.
        item('bath', planned: 10000, paid: 9000),
        item('bath', paid: 5000, status: ItemStatus.bought),
        item('bath'),
      ],
    );

    expect(
      summary.totals,
      const ItemTotals(
        planned: 60000,
        spent: 33000,
        plannedRemaining: 30000,
        itemCount: 5,
        boughtCount: 2,
      ),
    );
    expect(summary.totals.expectedTotal, 63000);
    expect(summary.remaining, 67000);
    expect(summary.isOverBudget, isFalse);
    expect(summary.isExpectedOverBudget, isFalse);

    expect(summary.byCategory.map((c) => c.category.id), [
      'kitchen',
      'bath',
      'bedroom',
    ]);
    expect(
      summary.byCategory[0].totals,
      const ItemTotals(
        planned: 50000,
        spent: 28000,
        plannedRemaining: 20000,
        itemCount: 2,
        boughtCount: 1,
      ),
    );
    expect(
      summary.byCategory[1].totals,
      const ItemTotals(
        planned: 10000,
        spent: 5000,
        plannedRemaining: 10000,
        itemCount: 3,
        boughtCount: 1,
      ),
    );
    expect(summary.byCategory[2].totals, const ItemTotals());
  });

  test('prices are line totals, not multiplied by quantity', () {
    final summary = BudgetSummary.from(
      totalBudget: 0,
      categories: [kitchen],
      items: [item('kitchen', planned: 60000)],
    );
    expect(summary.totals.planned, 60000);
  });

  test('flags spending and expected total over budget', () {
    final summary = BudgetSummary.from(
      totalBudget: 10000,
      categories: [kitchen],
      items: [
        item('kitchen', paid: 8000, status: ItemStatus.bought),
        item('kitchen', planned: 5000),
      ],
    );
    expect(summary.isOverBudget, isFalse);
    expect(summary.isExpectedOverBudget, isTrue);

    final over = BudgetSummary.from(
      totalBudget: 10000,
      categories: [kitchen],
      items: [item('kitchen', paid: 12000, status: ItemStatus.bought)],
    );
    expect(over.isOverBudget, isTrue);
    expect(over.remaining, -2000);
  });

  test('no budget set never counts as over budget', () {
    final summary = BudgetSummary.from(
      totalBudget: 0,
      categories: [kitchen],
      items: [item('kitchen', paid: 12000, status: ItemStatus.bought)],
    );
    expect(summary.hasBudget, isFalse);
    expect(summary.isOverBudget, isFalse);
  });

  test('ignores items of unknown categories', () {
    final summary = BudgetSummary.from(
      totalBudget: 0,
      categories: [kitchen],
      items: [item('gone', planned: 5000)],
    );
    expect(summary.totals, const ItemTotals());
  });
}
