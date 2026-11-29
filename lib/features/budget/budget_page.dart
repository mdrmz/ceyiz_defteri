import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/ceyiz_palette.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/ceyiz_components.dart';
import '../../core/widgets/ornaments.dart';
import '../../core/widgets/sandik_header.dart';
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
    final summary = ref.watch(budgetSummaryProvider);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _BudgetHeader(
              summary: summary.value,
              onEdit: (current) => _editBudget(context, ref, current),
            ),
          ),
          ...AsyncValueView.slivers(
            value: summary,
            data: (summary) => [
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 32),
                sliver: SliverList.list(
                  children: [
                    _SummaryCard(summary: summary),
                    SectionTitle(title: l10n.budgetByCategory),
                    ..._categoryTiles(context, summary),
                  ],
                ),
              ),
            ],
          ),
        ],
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
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: Text(
            AppLocalizations.of(context).budgetEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(color: CeyizPalette.of(context).inkSoft),
          ),
        ),
      ];
    }
    return [for (final group in groups) _CategoryTile(group: group)];
  }
}

/// Lid header holding the total budget and how much of it is used.
class _BudgetHeader extends StatelessWidget {
  const _BudgetHeader({required this.summary, required this.onEdit});

  final BudgetSummary? summary;
  final ValueChanged<int> onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    final summary = this.summary;
    final hasBudget = summary?.hasBudget ?? false;
    final total = summary?.totalBudget ?? 0;

    return SandikHeader(
      title: l10n.budgetHeaderTitle,
      titleAccent: l10n.budgetHeaderAccent,
      actions: [
        if (hasBudget)
          HeaderAction(
            key: const ValueKey('budget-edit'),
            tooltip: l10n.budgetEdit,
            icon: Icons.edit_outlined,
            onPressed: () => onEdit(total),
          ),
      ],
      child: summary == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.budgetTotalLabel.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: p.onHeaderMuted,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        hasBudget
                            ? formatKurus(summary.totalBudget)
                            : l10n.budgetNotSet,
                        key: const ValueKey('budget-total'),
                        style:
                            (hasBudget
                                    ? theme.textTheme.headlineMedium
                                    : theme.textTheme.titleLarge)
                                ?.copyWith(color: p.onHeader),
                      ),
                    ),
                    if (!hasBudget)
                      FilledButton(
                        key: const ValueKey('budget-edit'),
                        style: FilledButton.styleFrom(
                          backgroundColor: p.brass,
                          foregroundColor: CeyizPalette.light.headerTop,
                        ),
                        onPressed: () => onEdit(0),
                        child: Text(l10n.budgetSet),
                      ),
                  ],
                ),
                if (hasBudget) ...[
                  const SizedBox(height: 12),
                  BrassProgress(
                    value: summary.totals.spent / summary.totalBudget,
                    over: summary.isOverBudget,
                    trackColor: Colors.white.withValues(alpha: .16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.budgetUsedPercent(
                      (summary.totals.spent * 100 / summary.totalBudget)
                          .round(),
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: p.onHeaderMuted,
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    final totals = summary.totals;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (summary.isOverBudget || summary.isExpectedOverBudget)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.danger.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.danger.withValues(alpha: .35)),
            ),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: p.danger, size: 22),
                const SizedBox(width: 10),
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
                      color: p.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        StitchedCard(
          key: const ValueKey('budget-summary'),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.budgetDetailsTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: p.accent,
                  fontSize: 19,
                ),
              ),
              const SizedBox(height: 8),
              _AmountRow(
                label: l10n.budgetSpentLabel,
                amount: totals.spent,
                strong: true,
              ),
              if (summary.hasBudget)
                summary.isOverBudget
                    ? _AmountRow(
                        label: l10n.budgetOverLabel,
                        amount: -summary.remaining,
                        color: p.danger,
                        strong: true,
                      )
                    : _AmountRow(
                        label: l10n.budgetRemainingLabel,
                        amount: summary.remaining,
                        strong: true,
                      ),
              const _StitchDivider(),
              _AmountRow(
                label: l10n.budgetPlannedLabel,
                amount: totals.planned,
              ),
              _AmountRow(
                label: l10n.budgetPlannedRemainingLabel,
                amount: totals.plannedRemaining,
              ),
              _AmountRow(
                label: l10n.budgetExpectedLabel,
                amount: totals.expectedTotal,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StitchDivider extends StatelessWidget {
  const _StitchDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: CustomPaint(
        size: const Size.fromHeight(1),
        painter: _DashLinePainter(CeyizPalette.of(context).stitch),
      ),
    );
  }
}

class _DashLinePainter extends CustomPainter {
  const _DashLinePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    drawStitches(
      canvas,
      Path()
        ..moveTo(0, 0.5)
        ..lineTo(size.width, 0.5),
      Paint()
        ..color = color
        ..strokeWidth = 1.4
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_DashLinePainter old) => old.color != color;
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.color,
    this.strong = false,
  });

  final String label;
  final int amount;
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: color ?? (strong ? p.ink : p.inkSoft),
      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
    );
    final amountStyle = strong
        ? theme.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            color: color ?? p.accent,
            fontFeatures: const [FontFeature.tabularFigures()],
          )
        : theme.textTheme.bodyMedium?.copyWith(
            color: color ?? p.ink,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          Text(formatKurus(amount), style: amountStyle),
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
    final p = CeyizPalette.of(context);
    final totals = group.totals;
    final overPlan = totals.planned > 0 && totals.spent > totals.planned;

    return StitchedCard(
      key: ValueKey('budget-category-${group.category.id}'),
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Row(
        children: [
          IconMedallion(icon: CategoryIcons.resolve(group.category.icon)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        group.category.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      l10n.budgetBoughtCount(
                        totals.boughtCount,
                        totals.itemCount,
                      ),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: p.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BrassProgress(
                  value: totals.boughtCount / totals.itemCount,
                  height: 6,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.budgetCategoryAmounts(
                    formatKurus(totals.spent),
                    formatKurus(totals.planned),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: overPlan ? p.danger : p.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
