import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class ItemDetailPage extends StatelessWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemDetailTitle)),
      body: const SizedBox.shrink(),
    );
  }
}
