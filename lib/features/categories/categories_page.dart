import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/theme/ceyiz_palette.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/ceyiz_components.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/sandik_header.dart';
import '../../data/models/item_category.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'category_form_sheet.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showCategoryFormSheet(context);
    if (result == null) return;
    final spaceId = await ref.read(currentSpaceIdProvider.future);
    await ref
        .read(categoryRepositoryProvider)
        .createCategory(spaceId: spaceId, name: result.name, icon: result.icon);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final counts = ref.watch(itemCountsProvider).value ?? const {};
    final itemTotal = counts.values.fold(0, (a, b) => a + b);
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        heroTag: 'categories-fab',
        tooltip: l10n.categoryAdd,
        onPressed: () => _add(context, ref),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SandikHeader(
              title: l10n.categoriesHeaderTitle,
              titleAccent: l10n.categoriesHeaderAccent,
              child: Text(
                l10n.categoriesHeaderSummary(
                  categories.value?.length ?? 0,
                  itemTotal,
                ),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: CeyizPalette.of(context).onHeaderMuted),
              ),
            ),
          ),
          ...AsyncValueView.slivers(
            value: categories,
            data: (categories) => [
              if (categories.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.grid_view_rounded,
                    message: l10n.categoriesEmpty,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 6, bottom: 104),
                  sliver: _CategoryList(categories: categories, counts: counts),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.categories, required this.counts});

  final List<ItemCategory> categories;
  final Map<String, int> counts;

  void _reorder(WidgetRef ref, int oldIndex, int newIndex) {
    final ids = categories.map((c) => c.id).toList();
    final moved = ids.removeAt(oldIndex);
    ids.insert(newIndex, moved);
    ref.read(categoryRepositoryProvider).reorderCategories(ids);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SliverReorderableList(
      itemCount: categories.length,
      onReorderItem: (oldIndex, newIndex) => _reorder(ref, oldIndex, newIndex),
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Transform.scale(
          scale: 1 + 0.03 * Curves.easeOut.transform(animation.value),
          child: Material(type: MaterialType.transparency, child: child),
        ),
        child: child,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(category.id),
          index: index,
          child: _CategoryTile(
            category: category,
            itemCount: counts[category.id] ?? 0,
          ),
        );
      },
    );
  }
}

enum _CategoryAction { edit, delete }

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.category, required this.itemCount});

  final ItemCategory category;
  final int itemCount;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final result = await showCategoryFormSheet(context, initial: category);
    if (result == null) return;
    await ref
        .read(categoryRepositoryProvider)
        .updateCategory(category.id, name: result.name, icon: result.icon);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: l10n.categoryDeleteTitle,
      message: itemCount == 0
          ? l10n.categoryDeleteMessage(category.name)
          : l10n.categoryDeleteWithItemsMessage(category.name, itemCount),
    );
    if (!confirmed) return;
    await ref.read(categoryRepositoryProvider).deleteCategory(category.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.categoryDeleted)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = CeyizPalette.of(context);
    return StitchedCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      onTap: () => _edit(context, ref),
      child: Row(
        children: [
          IconMedallion(icon: CategoryIcons.resolve(category.icon)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.categoryItemCount(itemCount),
                  style: theme.textTheme.bodySmall?.copyWith(color: p.inkSoft),
                ),
              ],
            ),
          ),
          PopupMenuButton<_CategoryAction>(
            icon: Icon(Icons.more_vert, color: p.inkSoft),
            onSelected: (action) => switch (action) {
              _CategoryAction.edit => _edit(context, ref),
              _CategoryAction.delete => _delete(context, ref),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _CategoryAction.edit,
                child: Text(l10n.actionEdit),
              ),
              PopupMenuItem(
                value: _CategoryAction.delete,
                child: Text(l10n.actionDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
