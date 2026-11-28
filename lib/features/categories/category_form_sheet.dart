import 'package:material_ui/material_ui.dart';

import '../../core/constants/category_icons.dart';
import '../../data/models/item_category.dart';
import '../../l10n/app_localizations.dart';

typedef CategoryFormResult = ({String name, String icon});

/// Opens a bottom sheet to add or edit a category. Returns null if the user
/// cancels.
Future<CategoryFormResult?> showCategoryFormSheet(
  BuildContext context, {
  ItemCategory? initial,
}) {
  return showModalBottomSheet<CategoryFormResult>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => CategoryFormSheet(initial: initial),
  );
}

class CategoryFormSheet extends StatefulWidget {
  const CategoryFormSheet({super.key, this.initial});

  final ItemCategory? initial;

  @override
  State<CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<CategoryFormSheet> {
  static const _maxNameLength = 60;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: widget.initial?.name,
  );
  late String _icon = widget.initial?.icon ?? CategoryIcons.fallback;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((name: _name.text.trim(), icon: _icon));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null ? l10n.categoryAdd : l10n.categoryEdit,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              autofocus: widget.initial == null,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.categoryNameLabel),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return l10n.validationRequired;
                if (text.length > _maxNameLength) {
                  return l10n.validationTooLong(_maxNameLength);
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 16),
            Text(l10n.categoryIconLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in CategoryIcons.all.entries)
                  ChoiceChip(
                    key: ValueKey('icon-${entry.key}'),
                    label: Icon(entry.value, size: 20),
                    selected: entry.key == _icon,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _icon = entry.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
          ],
        ),
      ),
    );
  }
}
