import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/empty_state.dart';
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
    final hasCategories = categories.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navItems),
        actions: [
          IconButton(
            key: const ValueKey('open-starter-list'),
            tooltip: l10n.starterListOpen,
            icon: const Icon(Icons.playlist_add),
            onPressed: () => context.push(AppRoutes.starterList),
          ),
        ],
      ),
      floatingActionButton: hasCategories
          ? FloatingActionButton(
              heroTag: 'items-fab',
              tooltip: l10n.itemAdd,
              onPressed: () =>
                  context.push(AppRoutes.newItemIn(_categoryFilter)),
              child: const Icon(Icons.add),
            )
          : null,
      body: AsyncValueView(
        value: categories,
        data: (categories) {
          if (categories.isEmpty) {
            return EmptyState(
              icon: Icons.category,
              message: l10n.itemsNeedCategory,
              action: const _StarterListButton(),
            );
          }
          // Drop a filter whose category was deleted.
          final filter = categories.any((c) => c.id == _categoryFilter)
              ? _categoryFilter
              : null;
          return AsyncValueView(
            value: ref.watch(itemsProvider),
            data: (items) => items.isEmpty
                ? EmptyState(
                    icon: Icons.checklist,
                    message: l10n.itemsEmpty,
                    action: const _StarterListButton(),
                  )
                : Column(
                    children: [
                      _StatusFilterBar(
                        selected: _statusFilter,
                        onSelected: (value) =>
                            setState(() => _statusFilter = value),
                      ),
                      _CategoryFilterBar(
                        categories: categories,
                        selected: filter,
                        onSelected: (id) =>
                            setState(() => _categoryFilter = id),
                      ),
                      Expanded(
                        child: _GroupedItemList(
                          categories: [
                            for (final c in categories)
                              if (filter == null || c.id == filter) c,
                          ],
                          items: [
                            for (final item in items)
                              if (_matchesStatus(item)) item,
                          ],
                          emptyMessage:
                              filter == null &&
                                  _statusFilter == StatusFilter.all
                              ? l10n.itemsEmpty
                              : l10n.itemsEmptyForFilter,
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  bool _matchesStatus(Item item) => switch (_statusFilter) {
    StatusFilter.all => true,
    StatusFilter.planned => item.status == ItemStatus.planned,
    StatusFilter.bought => item.status == ItemStatus.bought,
  };
}

class _StarterListButton extends StatelessWidget {
  const _StarterListButton();

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: () => context.push(AppRoutes.starterList),
      icon: const Icon(Icons.playlist_add),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: SegmentedButton<StatusFilter>(
        key: const ValueKey('status-filter'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: StatusFilter.all, label: Text(l10n.filterAll)),
          ButtonSegment(
            value: StatusFilter.planned,
            label: Text(l10n.statusPlanned),
          ),
          ButtonSegment(
            value: StatusFilter.bought,
            label: Text(l10n.statusBought),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (values) => onSelected(values.single),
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
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(l10n.filterAll),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final category in categories)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                label: Text(category.name),
                selected: selected == category.id,
                onSelected: (isSelected) =>
                    onSelected(isSelected ? category.id : null),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupedItemList extends StatelessWidget {
  const _GroupedItemList({
    required this.categories,
    required this.items,
    required this.emptyMessage,
  });

  final List<ItemCategory> categories;
  final List<Item> items;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final byCategory = <String, List<Item>>{};
    for (final item in items) {
      byCategory.putIfAbsent(item.categoryId, () => []).add(item);
    }
    final groups = [
      for (final c in categories)
        if (byCategory[c.id] case final groupItems?) (c, groupItems),
    ];
    if (groups.isEmpty) {
      return EmptyState(icon: Icons.checklist, message: emptyMessage);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        for (final (category, groupItems) in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                Icon(
                  CategoryIcons.resolve(category.icon),
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  category.name,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          for (final item in groupItems) _ItemTile(item: item),
        ],
      ],
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bought = item.status == ItemStatus.bought;
    final price = bought ? item.paidPrice : item.plannedPrice;
    final cover = ref.watch(
      coverPhotosProvider.select((covers) => covers.value?[item.id]),
    );
    final priceText = Text(
      price == null ? l10n.itemNoPrice : formatKurus(price),
    );
    return ListTile(
      leading: Checkbox(
        key: ValueKey('item-bought-${item.id}'),
        value: bought,
        semanticLabel: bought ? l10n.itemMarkPlanned : l10n.itemMarkBought,
        onChanged: (_) => toggleItemBought(context, ref, item),
      ),
      title: Text(
        item.name,
        style: bought
            ? TextStyle(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : null,
      ),
      subtitle: Text(l10n.itemQuantityValue(item.quantity)),
      trailing: cover == null
          ? priceText
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  key: ValueKey('item-cover-${item.id}'),
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 40,
                    child: PhotoImage(
                      photo: cover,
                      cacheWidth: (40 * MediaQuery.devicePixelRatioOf(context))
                          .round(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                priceText,
              ],
            ),
      onTap: () => context.push(AppRoutes.itemDetail(item.id)),
    );
  }
}
