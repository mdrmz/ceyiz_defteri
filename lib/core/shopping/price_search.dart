/// Stores whose search page can be opened for an item.
enum ShoppingSite { akakce, cimri, trendyol, hepsiburada }

/// Extra query parameters that carry affiliate ids, per store.
///
/// Values come from `--dart-define` at build time so no id is stored in the
/// repository, for example:
/// `--dart-define=HEPSIBURADA_AFFILIATE_PARAMS=key=value&other=value`.
/// An empty value opens a plain search link.
class AffiliateConfig {
  const AffiliateConfig({this.params = const {}});

  /// Reads the affiliate parameters given with `--dart-define`.
  factory AffiliateConfig.fromEnvironment() {
    const trendyol = String.fromEnvironment('TRENDYOL_AFFILIATE_PARAMS');
    const hepsiburada = String.fromEnvironment('HEPSIBURADA_AFFILIATE_PARAMS');
    return AffiliateConfig(
      params: {
        if (trendyol.isNotEmpty) ShoppingSite.trendyol: trendyol,
        if (hepsiburada.isNotEmpty) ShoppingSite.hepsiburada: hepsiburada,
      },
    );
  }

  /// Raw query strings, such as `a=1&b=2`, keyed by store.
  final Map<ShoppingSite, String> params;
}

/// Builds the search link for [query] on [site].
Uri priceSearchUri(
  ShoppingSite site,
  String query, {
  AffiliateConfig affiliate = const AffiliateConfig(),
}) {
  final term = query.trim();
  final base = switch (site) {
    ShoppingSite.akakce => Uri.https('www.akakce.com', '/arama/', {'q': term}),
    ShoppingSite.cimri => Uri.https('www.cimri.com', '/arama', {'q': term}),
    ShoppingSite.trendyol => Uri.https('www.trendyol.com', '/sr', {'q': term}),
    ShoppingSite.hepsiburada => Uri.https('www.hepsiburada.com', '/ara', {
      'q': term,
    }),
  };
  final extra = affiliate.params[site];
  if (extra == null || extra.isEmpty) return base;
  // The search term always wins over a same-named affiliate parameter.
  return base.replace(
    queryParameters: {...Uri.splitQueryString(extra), ...base.queryParameters},
  );
}
