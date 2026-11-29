import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/item.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';
import 'item_photos_section.dart';
import 'mark_bought.dart';
import 'price_search_sheet.dart';

class ItemDetailPage extends ConsumerWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final String itemId;

  Future<void> _delete(BuildContext context, WidgetRef ref, Item item) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(itemRepositoryProvider);
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: l10n.itemDeleteTitle,
      message: l10n.itemDeleteMessage(item.name),
    );
    if (!confirmed || !context.mounted) return;
    // Leave the page first so it never shows the deleted state.
    context.pop();
    await repository.deleteItem(item.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.itemDeleted)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final itemValue = ref.watch(itemProvider(itemId));
    final item = itemValue.value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.itemDetailTitle),
        actions: [
          if (item != null) ...[
            IconButton(
              tooltip: l10n.actionEdit,
              icon: const Icon(Icons.edit),
              onPressed: () => context.push(AppRoutes.editItem(item.id)),
            ),
            IconButton(
              tooltip: l10n.actionDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, item),
            ),
          ],
        ],
      ),
      body: AsyncValueView(
        value: itemValue,
        data: (item) => item == null
            ? EmptyState(icon: Icons.search_off, message: l10n.itemNotFound)
            : _ItemDetails(item: item),
      ),
    );
  }
}

class _ItemDetails extends ConsumerWidget {
  const _ItemDetails({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final category = categories.where((c) => c.id == item.categoryId);

    final bought = item.status == ItemStatus.bought;

    String price(int? kurus) =>
        kurus == null ? l10n.itemNoPrice : formatKurus(kurus);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(item.name, style: theme.textTheme.headlineSmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: bought
              ? OutlinedButton.icon(
                  key: const ValueKey('item-toggle-bought'),
                  icon: const Icon(Icons.undo),
                  label: Text(l10n.itemMarkPlanned),
                  onPressed: () => toggleItemBought(context, ref, item),
                )
              : FilledButton.icon(
                  key: const ValueKey('item-toggle-bought'),
                  icon: const Icon(Icons.check),
                  label: Text(l10n.itemMarkBought),
                  onPressed: () => toggleItemBought(context, ref, item),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: OutlinedButton.icon(
            key: const ValueKey('item-price-search'),
            icon: const Icon(Icons.travel_explore),
            label: Text(l10n.priceSearchButton),
            onPressed: () => showPriceSearchSheet(context, ref, item.name),
          ),
        ),
        ItemPhotosSection(itemId: item.id),
        if (category.isNotEmpty)
          ListTile(
            leading: Icon(CategoryIcons.resolve(category.first.icon)),
            title: Text(category.first.name),
            subtitle: Text(l10n.itemCategoryLabel),
          ),
        ListTile(
          leading: Icon(
            bought ? Icons.check_circle : Icons.radio_button_unchecked,
            color: bought ? theme.colorScheme.primary : null,
          ),
          title: Text(bought ? l10n.statusBought : l10n.statusPlanned),
          subtitle: Text(l10n.itemStatusLabel),
        ),
        ListTile(
          leading: const Icon(Icons.numbers),
          title: Text(l10n.itemQuantityValue(item.quantity)),
          subtitle: Text(l10n.itemQuantityLabel),
        ),
        ListTile(
          leading: const Icon(Icons.sell_outlined),
          title: Text(price(item.plannedPrice)),
          subtitle: Text(l10n.itemPlannedPriceLabel),
        ),
        ListTile(
          leading: const Icon(Icons.payments_outlined),
          title: Text(price(item.paidPrice)),
          subtitle: Text(l10n.itemPaidPriceLabel),
        ),
        if (item.note != null)
          ListTile(
            leading: const Icon(Icons.notes),
            title: Text(item.note!),
            subtitle: Text(l10n.itemNoteLabel),
          ),
      ],
    );
  }
}
