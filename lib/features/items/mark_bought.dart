import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/money.dart';
import '../../data/models/item.dart';
import '../../data/repository/providers.dart';
import '../../l10n/app_localizations.dart';

/// Flips an item between planned and bought.
///
/// Marking an item bought first asks for the paid price, prefilled with the
/// last paid price or the planned price. Returns whether the status changed.
Future<bool> toggleItemBought(
  BuildContext context,
  WidgetRef ref,
  Item item,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final repository = ref.read(itemRepositoryProvider);

  if (item.status == ItemStatus.bought) {
    await repository.markPlanned(item.id);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.itemMarkedPlanned(item.name))),
    );
    return true;
  }

  final result = await showDialog<_PaidPriceResult>(
    context: context,
    builder: (context) => _MarkBoughtDialog(item: item),
  );
  if (result == null) return false;
  await repository.markBought(item.id, paidPrice: result.paidPrice);
  messenger.showSnackBar(
    SnackBar(content: Text(l10n.itemMarkedBought(item.name))),
  );
  return true;
}

typedef _PaidPriceResult = ({int? paidPrice});

class _MarkBoughtDialog extends StatefulWidget {
  const _MarkBoughtDialog({required this.item});

  final Item item;

  @override
  State<_MarkBoughtDialog> createState() => _MarkBoughtDialogState();
}

class _MarkBoughtDialogState extends State<_MarkBoughtDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _price = TextEditingController(
    text: switch (widget.item.paidPrice ?? widget.item.plannedPrice) {
      final kurus? => kurusToInput(kurus),
      null => '',
    },
  );

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final text = _price.text.trim();
    Navigator.of(context)
        .pop((paidPrice: text.isEmpty ? null : parseLiraToKurus(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.markBoughtTitle(widget.item.name)),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('mark-bought-price'),
          controller: _price,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.itemPaidPriceLabel,
            helperText: l10n.markBoughtHint,
            helperMaxLines: 2,
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return null;
            return parseLiraToKurus(text) == null ? l10n.validationPrice : null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.actionConfirm)),
      ],
    );
  }
}
