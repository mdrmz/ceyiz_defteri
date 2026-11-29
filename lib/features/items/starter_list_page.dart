import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../core/widgets/async_value_view.dart';
import '../../data/models/item.dart';
import '../../data/models/item_category.dart';
import '../../data/repository/providers.dart';
import '../../data/templates/starter_list.dart';
import '../../l10n/app_localizations.dart';

/// Lower-cases [text] the Turkish way ("I" → "ı", "İ" → "i") and trims it,
/// so names can be compared regardless of case.
String normalizeName(String text) =>
    text.trim().replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// The user's category for [starter]: one with the same name, else one with
/// the same icon, else null.
ItemCategory? matchCategory(
  StarterCategory starter,
  AppLocalizations l10n,
  List<ItemCategory> categories,
) {
  final name = normalizeName(starter.name(l10n));
  for (final c in categories) {
    if (normalizeName(c.name) == name) return c;
  }
  for (final c in categories) {
    if (c.icon == starter.icon) return c;
  }
  return null;
}

/// Lets the user pick typical trousseau items from the starter list and add
/// them in one go. Items already in the list are shown as added.
class StarterListPage extends ConsumerStatefulWidget {
  const StarterListPage({super.key});

  @override
  ConsumerState<StarterListPage> createState() => _StarterListPageState();
}

class _StarterListPageState extends ConsumerState<StarterListPage> {
  final _selected = <StarterItem>{};
  bool _saving = false;

  Future<void> _addSelected() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final spaceId = await ref.read(currentSpaceIdProvider.future);
      final categoryRepo = ref.read(categoryRepositoryProvider);
      final categories = await ref.read(categoriesProvider.future);
      final inputs = <ItemInput>[];
      for (final starter in starterCategories) {
        final picked = [
          for (final item in starter.items)
            if (_selected.contains(item)) item,
        ];
        if (picked.isEmpty) continue;
        final category =
            matchCategory(starter, l10n, categories) ??
            await categoryRepo.createCategory(
              spaceId: spaceId,
              name: starter.name(l10n),
              icon: starter.icon,
            );
        for (final item in picked) {
          inputs.add(
            ItemInput(
              categoryId: category.id,
              name: item.name(l10n),
              quantity: item.quantity,
            ),
          );
        }
      }
      await ref.read(itemRepositoryProvider).createItems(spaceId, inputs);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.starterListAdded(inputs.length))),
      );
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = _selected.length;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.starterListTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton(
            key: const ValueKey('starter-add-selected'),
            onPressed: count == 0 || _saving ? null : _addSelected,
            child: Text(l10n.starterListAddSelected(count)),
          ),
        ),
      ),
      body: AsyncValueView(
        value: ref.watch(itemsProvider),
        data: (items) {
          final existing = {for (final i in items) normalizeName(i.name)};
          bool added(StarterItem item) =>
              existing.contains(normalizeName(item.name(l10n)));
          final allAdded = starterCategories.every((c) => c.items.every(added));
          return ListView(
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              if (allAdded)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(l10n.starterListAllAdded),
                ),
              for (final starter in starterCategories)
                ..._buildCategory(context, starter, added),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildCategory(
    BuildContext context,
    StarterCategory starter,
    bool Function(StarterItem) added,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final available = [
      for (final item in starter.items)
        if (!added(item)) item,
    ];
    final allSelected =
        available.isNotEmpty && available.every(_selected.contains);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
        child: Row(
          children: [
            Icon(
              CategoryIcons.resolve(starter.icon),
              size: 18,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                starter.name(l10n),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            TextButton(
              key: ValueKey('starter-toggle-${starter.icon}'),
              onPressed: available.isEmpty
                  ? null
                  : () => setState(() {
                      if (allSelected) {
                        _selected.removeAll(available);
                      } else {
                        _selected.addAll(available);
                      }
                    }),
              child: Text(
                allSelected
                    ? l10n.starterListClearAll
                    : l10n.starterListSelectAll,
              ),
            ),
          ],
        ),
      ),
      for (final item in starter.items)
        if (added(item))
          CheckboxListTile(
            key: ValueKey('starter-item-${item.id}'),
            value: true,
            onChanged: null,
            title: Text(item.name(l10n)),
            subtitle: Text(l10n.starterListAlreadyAdded),
          )
        else
          CheckboxListTile(
            key: ValueKey('starter-item-${item.id}'),
            value: _selected.contains(item),
            onChanged: (checked) => setState(() {
              if (checked ?? false) {
                _selected.add(item);
              } else {
                _selected.remove(item);
              }
            }),
            title: Text(item.name(l10n)),
            subtitle: Text(l10n.itemQuantityValue(item.quantity)),
          ),
    ];
  }
}
