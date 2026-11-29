import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/invite_code.dart';
import '../../l10n/app_localizations.dart';

/// Asks for an invite code. Returns the code as typed, or null when the
/// dialog was closed.
Future<String?> showJoinDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _JoinDialog());

class _JoinDialog extends StatefulWidget {
  const _JoinDialog();

  @override
  State<_JoinDialog> createState() => _JoinDialogState();
}

class _JoinDialogState extends State<_JoinDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid => InviteCode.normalize(_controller.text) != null;

  void _submit() {
    if (_valid) Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.sharingJoinTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(letterSpacing: 4),
            inputFormatters: [
              LengthLimitingTextInputFormatter(9),
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9\s-]')),
            ],
            decoration: InputDecoration(hintText: l10n.sharingJoinHint),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.sharingJoinNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _valid ? _submit : null,
          child: Text(l10n.sharingJoinAction),
        ),
      ],
    );
  }
}
