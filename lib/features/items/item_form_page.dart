import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/async_value_view.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/item.dart';
import '../../data/models/item_category.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';

/// Adds a new item, or edits the item with [itemId].
class ItemFormPage extends ConsumerStatefulWidget {
  const ItemFormPage({super.key, this.itemId, this.initialCategoryId});

  final String? itemId;
  final String? initialCategoryId;

  @override
  ConsumerState<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends ConsumerState<ItemFormPage> {
  final _formStateKey = GlobalKey<_ItemFormState>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.itemId;
    final initialCategoryId = widget.initialCategoryId;
    final categories = ref.watch(categoriesProvider);
    final item = id == null
        ? const AsyncData<Item?>(null)
        : ref.watch(itemProvider(id));
    final showsForm =
        (categories.value?.isNotEmpty ?? false) &&
        (id == null || item.value != null);

    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? l10n.itemAdd : l10n.itemEdit),
        actions: [
          if (showsForm)
            // Reachable while the keyboard hides the button below the form.
            TextButton(
              key: const ValueKey('item-save-top'),
              onPressed: () => _formStateKey.currentState?.save(),
              child: Text(l10n.actionSave),
            ),
        ],
      ),
      body: AsyncValueView(
        value: categories,
        data: (categories) => AsyncValueView(
          value: item,
          data: (item) {
            if (id != null && item == null) {
              return EmptyState(
                icon: Icons.search_off,
                message: l10n.itemNotFound,
              );
            }
            if (categories.isEmpty) {
              return EmptyState(
                icon: Icons.category,
                message: l10n.itemsNeedCategory,
              );
            }
            return _ItemForm(
              key: _formStateKey,
              categories: categories,
              initial: item,
              initialCategoryId: initialCategoryId,
            );
          },
        ),
      ),
    );
  }
}

class _ItemForm extends ConsumerStatefulWidget {
  const _ItemForm({
    super.key,
    required this.categories,
    required this.initial,
    required this.initialCategoryId,
  });

  final List<ItemCategory> categories;
  final Item? initial;
  final String? initialCategoryId;

  @override
  ConsumerState<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends ConsumerState<_ItemForm> {
  static const _maxNameLength = 120;

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _quantity = TextEditingController(
    text: '${widget.initial?.quantity ?? 1}',
  );
  late final _plannedPrice = TextEditingController(
    text: _priceText(widget.initial?.plannedPrice),
  );
  late final _paidPrice = TextEditingController(
    text: _priceText(widget.initial?.paidPrice),
  );
  late final _note = TextEditingController(text: widget.initial?.note);
  late String _categoryId = _pickInitialCategory();
  bool _saving = false;

  static String _priceText(int? kurus) =>
      kurus == null ? '' : kurusToInput(kurus);

  String _pickInitialCategory() {
    final ids = widget.categories.map((c) => c.id).toSet();
    for (final candidate in [
      widget.initial?.categoryId,
      widget.initialCategoryId,
    ]) {
      if (candidate != null && ids.contains(candidate)) return candidate;
    }
    return widget.categories.first.id;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _quantity,
      _plannedPrice,
      _paidPrice,
      _note,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final input = ItemInput(
      categoryId: _categoryId,
      name: _name.text,
      quantity: int.parse(_quantity.text.trim()),
      plannedPrice: parseLiraToKurus(_plannedPrice.text),
      paidPrice: parseLiraToKurus(_paidPrice.text),
      note: _note.text,
    );
    final repository = ref.read(itemRepositoryProvider);
    final initial = widget.initial;
    if (initial == null) {
      final spaceId = await ref.read(currentSpaceIdProvider.future);
      await repository.createItem(spaceId, input);
    } else {
      await repository.updateItem(initial.id, input);
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    String? validatePrice(String? value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return null;
      return parseLiraToKurus(text) == null ? l10n.validationPrice : null;
    }

    const gap = SizedBox(height: 16);
    const priceKeyboard = TextInputType.numberWithOptions(decimal: true);

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            key: const ValueKey('item-name'),
            controller: _name,
            autofocus: widget.initial == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.itemNameLabel),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) return l10n.validationRequired;
              if (text.length > _maxNameLength) {
                return l10n.validationTooLong(_maxNameLength);
              }
              return null;
            },
          ),
          gap,
          DropdownButtonFormField<String>(
            key: const ValueKey('item-category'),
            initialValue: _categoryId,
            decoration: InputDecoration(labelText: l10n.itemCategoryLabel),
            items: [
              for (final category in widget.categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Row(
                    children: [
                      Icon(CategoryIcons.resolve(category.icon), size: 20),
                      const SizedBox(width: 12),
                      Text(category.name),
                    ],
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _categoryId = value);
            },
          ),
          gap,
          TextFormField(
            key: const ValueKey('item-quantity'),
            controller: _quantity,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.itemQuantityLabel),
            validator: (value) {
              final quantity = int.tryParse(value?.trim() ?? '');
              return quantity == null || quantity < 1
                  ? l10n.validationQuantity
                  : null;
            },
          ),
          gap,
          TextFormField(
            key: const ValueKey('item-planned-price'),
            controller: _plannedPrice,
            keyboardType: priceKeyboard,
            decoration: InputDecoration(labelText: l10n.itemPlannedPriceLabel),
            validator: validatePrice,
          ),
          gap,
          TextFormField(
            key: const ValueKey('item-paid-price'),
            controller: _paidPrice,
            keyboardType: priceKeyboard,
            decoration: InputDecoration(labelText: l10n.itemPaidPriceLabel),
            validator: validatePrice,
          ),
          gap,
          TextFormField(
            key: const ValueKey('item-note'),
            controller: _note,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.itemNoteLabel),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : save,
            child: Text(l10n.actionSave),
          ),
        ],
      ),
    );
  }
}
