import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navCategories)),
      floatingActionButton: FloatingActionButton(
        heroTag: 'categories-fab',
        tooltip: l10n.categoryAdd,
        onPressed: () => _add(context, ref),
        child: const Icon(Icons.add),
      ),
      body: AsyncValueView(
        value: ref.watch(categoriesProvider),
        data: (categories) => categories.isEmpty
            ? EmptyState(icon: Icons.category, message: l10n.categoriesEmpty)
            : _CategoryList(categories: categories),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.categories});

  final List<ItemCategory> categories;

  void _reorder(WidgetRef ref, int oldIndex, int newIndex) {
    final ids = categories.map((c) => c.id).toList();
    final moved = ids.removeAt(oldIndex);
    ids.insert(newIndex, moved);
    ref.read(categoryRepositoryProvider).reorderCategories(ids);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(itemCountsProvider).value ?? const {};
    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: categories.length,
      onReorderItem: (oldIndex, newIndex) => _reorder(ref, oldIndex, newIndex),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryTile(
          key: ValueKey(category.id),
          category: category,
          itemCount: counts[category.id] ?? 0,
        );
      },
    );
  }
}

enum _CategoryAction { edit, delete }

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    super.key,
    required this.category,
    required this.itemCount,
  });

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
    return ListTile(
      leading: CircleAvatar(child: Icon(CategoryIcons.resolve(category.icon))),
      title: Text(category.name),
      subtitle: Text(l10n.categoryItemCount(itemCount)),
      onTap: () => _edit(context, ref),
      trailing: PopupMenuButton<_CategoryAction>(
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
    );
  }
}
