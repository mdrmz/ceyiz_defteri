import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'price_search.dart';

/// Opens a link outside the app and reports whether it worked.
typedef LinkOpener = Future<bool> Function(Uri uri);

Future<bool> _openExternally(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Exception {
    return false;
  }
}

/// Tests override this so no real browser is started.
final linkOpenerProvider = Provider<LinkOpener>((ref) => _openExternally);

final affiliateConfigProvider = Provider<AffiliateConfig>(
  (ref) => AffiliateConfig.fromEnvironment(),
);
