import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../data/models/budget_summary.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'budget_amount_dialog.dart';

class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(budgetRepositoryProvider);
    final spaceId = await ref.read(currentSpaceIdProvider.future);
    if (!context.mounted) return;
    final amount = await showBudgetAmountDialog(context, initial: current);
    if (amount == null) return;
    await repository.setTotalBudget(spaceId, amount);
    messenger.showSnackBar(SnackBar(content: Text(l10n.budgetSaved)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navBudget)),
      body: AsyncValueView(
        value: ref.watch(budgetSummaryProvider),
        data: (summary) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _SummaryCard(
              summary: summary,
              onEdit: () => _editBudget(context, ref, summary.totalBudget),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.budgetByCategory,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ..._categoryTiles(context, summary),
          ],
        ),
      ),
    );
  }

  List<Widget> _categoryTiles(BuildContext context, BudgetSummary summary) {
    final groups = [
      for (final group in summary.byCategory)
        if (group.totals.itemCount > 0) group,
    ];
    if (groups.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            AppLocalizations.of(context).budgetEmpty,
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    return [for (final group in groups) _CategoryTile(group: group)];
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary, required this.onEdit});

  final BudgetSummary summary;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totals = summary.totals;

    return Card(
      key: const ValueKey('budget-summary'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.budgetTotalLabel,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.hasBudget
                            ? formatKurus(summary.totalBudget)
                            : l10n.budgetNotSet,
                        key: const ValueKey('budget-total'),
                        style: theme.textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                summary.hasBudget
                    ? IconButton(
                        key: const ValueKey('budget-edit'),
                        tooltip: l10n.budgetEdit,
                        icon: const Icon(Icons.edit),
                        onPressed: onEdit,
                      )
                    : FilledButton.tonal(
                        key: const ValueKey('budget-edit'),
                        onPressed: onEdit,
                        child: Text(l10n.budgetSet),
                      ),
              ],
            ),
            if (summary.hasBudget) ...[
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: (totals.spent / summary.totalBudget).clamp(0.0, 1.0),
                color: summary.isOverBudget ? colors.error : null,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            const SizedBox(height: 16),
            _AmountRow(label: l10n.budgetSpentLabel, amount: totals.spent),
            if (summary.hasBudget)
              summary.isOverBudget
                  ? _AmountRow(
                      label: l10n.budgetOverLabel,
                      amount: -summary.remaining,
                      color: colors.error,
                    )
                  : _AmountRow(
                      label: l10n.budgetRemainingLabel,
                      amount: summary.remaining,
                    ),
            const Divider(height: 24),
            _AmountRow(label: l10n.budgetPlannedLabel, amount: totals.planned),
            _AmountRow(
              label: l10n.budgetPlannedRemainingLabel,
              amount: totals.plannedRemaining,
            ),
            _AmountRow(
              label: l10n.budgetExpectedLabel,
              amount: totals.expectedTotal,
            ),
            if (summary.isOverBudget || summary.isExpectedOverBudget) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.warning_amber, color: colors.error, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      summary.isOverBudget
                          ? l10n.budgetOverWarning(
                              formatKurus(-summary.remaining),
                            )
                          : l10n.budgetExpectedOverWarning(
                              formatKurus(
                                totals.expectedTotal - summary.totalBudget,
                              ),
                            ),
                      key: const ValueKey('budget-warning'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount, this.color});

  final String label;
  final int amount;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(formatKurus(amount), style: style),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.group});

  final CategoryTotals group;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final totals = group.totals;
    final overPlan = totals.planned > 0 && totals.spent > totals.planned;

    return Card(
      key: ValueKey('budget-category-${group.category.id}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  CategoryIcons.resolve(group.category.icon),
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    group.category.name,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                Text(
                  l10n.budgetBoughtCount(totals.boughtCount, totals.itemCount),
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: totals.boughtCount / totals.itemCount,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.budgetCategoryAmounts(
                formatKurus(totals.spent),
                formatKurus(totals.planned),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: overPlan ? theme.colorScheme.error : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
