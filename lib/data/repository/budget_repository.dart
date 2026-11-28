/// Reads and writes the total budget of a space. The spent amount is not
/// stored; it is derived from bought items.
abstract interface class BudgetRepository {
  /// Total budget of the space in kuruş, or 0 when none is set.
  Stream<int> watchTotalBudget(String spaceId);

  /// Sets the total budget of the space in kuruş.
  Future<void> setTotalBudget(String spaceId, int amount);
}
