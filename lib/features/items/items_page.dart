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

class ItemsPage extends ConsumerStatefulWidget {
  const ItemsPage({super.key});

  @override
  ConsumerState<ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends ConsumerState<ItemsPage> {
  /// Selected category filter; null shows every category.
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final hasCategories = categories.value?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navItems)),
      floatingActionButton: hasCategories
          ? FloatingActionButton(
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
            );
          }
          // Drop a filter whose category was deleted.
          final filter = categories.any((c) => c.id == _categoryFilter)
              ? _categoryFilter
              : null;
          return AsyncValueView(
            value: ref.watch(itemsProvider),
            data: (items) => items.isEmpty
                ? EmptyState(icon: Icons.checklist, message: l10n.itemsEmpty)
                : Column(
                    children: [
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
                          items: items,
                        ),
                      ),
                    ],
                  ),
          );
        },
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
  const _GroupedItemList({required this.categories, required this.items});

  final List<ItemCategory> categories;
  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
      return EmptyState(icon: Icons.checklist, message: l10n.itemsEmpty);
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

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final price = item.paidPrice ?? item.plannedPrice;
    return ListTile(
      title: Text(item.name),
      subtitle: Text(l10n.itemQuantityValue(item.quantity)),
      trailing: Text(price == null ? l10n.itemNoPrice : formatKurus(price)),
      onTap: () => context.push(AppRoutes.itemDetail(item.id)),
    );
  }
}
