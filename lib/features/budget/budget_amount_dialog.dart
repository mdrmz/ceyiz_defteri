import 'package:material_ui/material_ui.dart';

import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';

/// Asks for the total budget in lira. Returns kuruş, or null if cancelled.
Future<int?> showBudgetAmountDialog(BuildContext context, {int? initial}) {
  return showDialog<int>(
    context: context,
    builder: (context) => _BudgetAmountDialog(initial: initial),
  );
}

class _BudgetAmountDialog extends StatefulWidget {
  const _BudgetAmountDialog({this.initial});

  final int? initial;

  @override
  State<_BudgetAmountDialog> createState() => _BudgetAmountDialogState();
}

class _BudgetAmountDialogState extends State<_BudgetAmountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController(
    text: switch (widget.initial) {
      final kurus? when kurus > 0 => kurusToInput(kurus),
      _ => '',
    },
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(parseLiraToKurus(_amount.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasBudget = (widget.initial ?? 0) > 0;
    return AlertDialog(
      title: Text(hasBudget ? l10n.budgetEdit : l10n.budgetSet),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const ValueKey('budget-amount'),
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: '${l10n.budgetTotalLabel} (₺)',
            helperText: l10n.budgetAmountHint,
          ),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (text.isEmpty) return l10n.validationRequired;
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
        FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
      ],
    );
  }
}
