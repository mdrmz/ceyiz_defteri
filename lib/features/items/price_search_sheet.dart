import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/shopping/link_opener.dart';
import '../../core/shopping/price_search.dart';
import '../../l10n/app_localizations.dart';

/// Lets the user pick a store and opens its search for [itemName].
Future<void> showPriceSearchSheet(
  BuildContext context,
  WidgetRef ref,
  String itemName,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  // Read before the sheet opens; the page may be gone when it closes.
  final affiliate = ref.read(affiliateConfigProvider);
  final openLink = ref.read(linkOpenerProvider);
  final site = await showModalBottomSheet<ShoppingSite>(
    context: context,
    showDragHandle: true,
    // Lets the sheet grow to fit every store; it scrolls on small screens.
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text(
                l10n.priceSearchTitle(itemName),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.priceSearchHint),
            ),
            for (final site in ShoppingSite.values)
              ListTile(
                key: ValueKey('price-search-${site.name}'),
                leading: const Icon(Icons.open_in_new),
                title: Text(_siteName(l10n, site)),
                onTap: () => Navigator.of(context).pop(site),
              ),
          ],
        ),
      ),
    ),
  );
  if (site == null) return;
  final uri = priceSearchUri(site, itemName, affiliate: affiliate);
  final opened = await openLink(uri);
  if (!opened) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.priceSearchFailed)));
  }
}

String _siteName(AppLocalizations l10n, ShoppingSite site) => switch (site) {
  ShoppingSite.akakce => l10n.siteAkakce,
  ShoppingSite.cimri => l10n.siteCimri,
  ShoppingSite.trendyol => l10n.siteTrendyol,
  ShoppingSite.hepsiburada => l10n.siteHepsiburada,
};
