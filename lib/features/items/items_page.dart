import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/ceyiz_palette.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/ceyiz_components.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sandik_header.dart';
import '../../data/models/item.dart';
import '../../data/models/item_category.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'mark_bought.dart';
import 'photo_image.dart';

/// Which items the list shows by purchase status.
enum StatusFilter { all, planned, bought }

class ItemsPage extends ConsumerStatefulWidget {
  const ItemsPage({super.key});

  @override
  ConsumerState<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends ConsumerState<ItemsPage> {
  /// Selected category filter; null shows every category.
  String? _categoryFilter;

  StatusFilter _statusFilter = StatusFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final items = ref.watch(itemsProvider);
    final hasCategories = categories.value?.isNotEmpty ?? false;

    return Scaffold(
      floatingActionButton: hasCategories
          ? FloatingActionButton(
              heroTag: 'items-fab',
              tooltip: l10n.itemAdd,
              onPressed: () =>
                  context.push(AppRoutes.newItemIn(_categoryFilter)),
              child: const Icon(Icons.add_rounded, size: 30),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _ItemsHeader(items: items.value)),
          ...AsyncValueView.slivers(
            value: categories,
            data: (categories) {
              if (categories.isEmpty) {
                return [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.category,
                      showChest: true,
                      title: l10n.itemsNoCategoryTitle,
                      message: l10n.itemsNeedCategory,
                      action: const _StarterListButton(),
                    ),
                  ),
                ];
              }
              // Drop a filter whose category was deleted.
              final filter = categories.any((c) => c.id == _categoryFilter)
                  ? _categoryFilter
                  : null;
              return AsyncValueView.slivers(
                value: items,
                data: (items) => items.isEmpty
                    ? [
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            icon: Icons.checklist,
                            showChest: true,
                            title: l10n.itemsEmptyTitle,
                            message: l10n.itemsEmpty,
                            action: const _StarterListButton(),
                          ),
                        ),
                      ]
                    : [
                        SliverToBoxAdapter(
                          child: _StatusFilterBar(
                            selected: _statusFilter,
                            onSelected: (value) =>
                                setState(() => _statusFilter = value),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: _CategoryFilterBar(
                            categories: categories,
                            selected: filter,
                            onSelected: (id) =>
                                setState(() => _categoryFilter = id),
                          ),
                        ),
                        ..._groupedItems(
                          context,
                          categories: [
                            for (final c in categories)
                              if (filter == null || c.id == filter) c,
                          ],
                          allItems: items,
                        ),
                      ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _groupedItems(
    BuildContext context, {
    required List<ItemCategory> categories,
    required List<Item> allItems,
  }) {
    final l10n = AppLocalizations.of(context);
    final byCategory = <String, List<Item>>{};
    final boughtIn = <String, int>{};
    final totalIn = <String, int>{};
    for (final item in allItems) {
      totalIn.update(item.categoryId, (n) => n + 1, ifAbsent: () => 1);
      if (item.status == ItemStatus.bought) {
        boughtIn.update(item.categoryId, (n) => n + 1, ifAbsent: () => 1);
      }
      if (_matchesStatus(item)) {
        byCategory.putIfAbsent(item.categoryId, () => []).add(item);
      }
    }
    final groups = [
      for (final c in categories)
        if (byCategory[c.id] case final groupItems?) (c, groupItems),
    ];
    if (groups.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.search_off_rounded,
            title: l10n.itemsFilterEmptyTitle,
            message: l10n.itemsEmptyForFilter,
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.only(bottom: 104),
        sliver: SliverList.list(
          children: [
            for (final (category, groupItems) in groups) ...[
              SectionTitle(
                title: category.name,
                icon: CategoryIcons.resolve(category.icon),
                trailing: l10n.budgetBoughtCount(
                  boughtIn[category.id] ?? 0,
                  totalIn[category.id] ?? 0,
                ),
              ),
              for (final item in groupItems)
                _ItemCard(key: ValueKey('item-${item.id}'), item: item),
            ],
          ],
        ),
      ),
    ];
  }

  bool _matchesStatus(Item item) => switch (_statusFilter) {
    StatusFilter.all => true,
    StatusFilter.planned => item.status == ItemStatus.planned,
    StatusFilter.bought => item.status == ItemStatus.bought,
  };
}

/// Chest-lid header with how full the trousseau is.
class _ItemsHeader extends ConsumerWidget {
  const _ItemsHeader({required this.items});

  final List<Item>? items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = CeyizPalette.of(context);
    final theme = Theme.of(context);
    final all = items ?? const <Item>[];
    final bought = all.where((i) => i.status == ItemStatus.bought).length;
    final ratio = all.isEmpty ? 0.0 : bought / all.length;
    final spent = ref.watch(budgetSummaryProvider).value?.totals.spent ?? 0;
    final small = theme.textTheme.labelMedium?.copyWith(color: p.onHeaderMuted);

    return SandikHeader(
      title: l10n.itemsHeaderTitle,
      titleAccent: l10n.itemsHeaderFilled((ratio * 100).round()),
      actions: [
        HeaderAction(
          key: const ValueKey('open-starter-list'),
          tooltip: l10n.starterListOpen,
          icon: Icons.auto_awesome_outlined,
          onPressed: () => context.push(AppRoutes.starterList),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.itemsHeaderProgress(bought, all.length),
                  style: small,
                ),
              ),
              Text(
                l10n.itemsHeaderSpent(formatKurus(spent)),
                style: small?.copyWith(color: p.brassLight),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BrassProgress(
            value: ratio,
            trackColor: Colors.white.withValues(alpha: .16),
          ),
        ],
      ),
    );
  }
}

class _StarterListButton extends StatelessWidget {
  const _StarterListButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => context.push(AppRoutes.starterList),
      icon: const Icon(Icons.auto_awesome_outlined),
      label: Text(AppLocalizations.of(context).starterListOpen),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.selected, required this.onSelected});

  final StatusFilter selected;
  final ValueChanged<StatusFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
      child: PillSwitch<StatusFilter>(
        key: const ValueKey('status-filter'),
        options: [
          (StatusFilter.all, l10n.filterAll),
          (StatusFilter.planned, l10n.statusPlanned),
          (StatusFilter.bought, l10n.statusBought),
        ],
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<ItemCategory> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 58,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        children: [
          StitchChip(
            key: const ValueKey('category-filter-all'),
            label: l10n.filterAll,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            StitchChip(
              key: ValueKey('category-filter-${category.id}'),
              label: category.name,
              icon: CategoryIcons.resolve(category.icon),
              selected: selected == category.id,
              onTap: () =>
                  onSelected(selected == category.id ? null : category.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    final bought = item.status == ItemStatus.bought;
    final price = bought ? item.paidPrice : item.plannedPrice;
    final note = item.note;
    final cover = ref.watch(
      coverPhotosProvider.select((covers) => covers.value?[item.id]),
    );

    return StitchedCard(
      faded: bought,
      padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
      onTap: () => context.push(AppRoutes.itemDetail(item.id)),
      child: Row(
        children: [
          HeartCheck(
            key: ValueKey('item-bought-${item.id}'),
            value: bought,
            semanticLabel: bought ? l10n.itemMarkPlanned : l10n.itemMarkBought,
            onChanged: (_) => toggleItemBought(context, ref, item),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: bought ? p.inkSoft : p.ink,
                    decoration: bought ? TextDecoration.lineThrough : null,
                    decorationColor: p.brass,
                    decorationThickness: 2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    l10n.itemQuantityValue(item.quantity),
                    if (note != null && note.isNotEmpty) note,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
          if (cover != null) ...[
            const SizedBox(width: 10),
            ClipRRect(
              key: ValueKey('item-cover-${item.id}'),
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 42,
                child: PhotoImage(
                  photo: cover,
                  cacheWidth: (42 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                ),
              ),
            ),
          ],
          const SizedBox(width: 12),
          Text(
            price == null ? l10n.itemNoPrice : formatKurus(price),
            style: price == null
                ? theme.textTheme.bodySmall?.copyWith(
                    color: p.inkSoft,
                    fontStyle: FontStyle.italic,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: bought ? p.inkSoft : p.accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
          ),
        ],
      ),
    );
  }
}
