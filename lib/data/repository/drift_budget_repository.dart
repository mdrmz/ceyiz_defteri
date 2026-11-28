import 'package:drift/drift.dart';

import '../drift/app_database.dart' as db;
import 'budget_repository.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db);

  final db.AppDatabase _db;

  @override
  Stream<int> watchTotalBudget(String spaceId) {
    final query = _db.select(_db.budgets)
      ..where((b) => b.spaceId.equals(spaceId) & b.isDeleted.equals(false));
    return query.watchSingleOrNull().map((row) => row?.totalAmount ?? 0);
  }

  @override
  Future<void> setTotalBudget(String spaceId, int amount) async {
    if (amount < 0) {
      throw ArgumentError.value(amount, 'amount', 'must not be negative');
    }
    await _db
        .into(_db.budgets)
        .insertOnConflictUpdate(
          db.BudgetsCompanion.insert(
            spaceId: spaceId,
            totalAmount: Value(amount),
            isDeleted: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }
}
