import 'package:ceyiz_defteri/core/shopping/price_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds a search link for every store with the item name', () {
    expect(
      priceSearchUri(ShoppingSite.akakce, ' Çay takımı ').toString(),
      'https://www.akakce.com/arama/?q=%C3%87ay+tak%C4%B1m%C4%B1',
    );
    expect(
      priceSearchUri(ShoppingSite.cimri, 'Ütü').toString(),
      'https://www.cimri.com/arama?q=%C3%9Ct%C3%BC',
    );
    expect(
      priceSearchUri(ShoppingSite.trendyol, 'Yorgan').toString(),
      'https://www.trendyol.com/sr?q=Yorgan',
    );
    expect(
      priceSearchUri(ShoppingSite.hepsiburada, 'Yorgan').toString(),
      'https://www.hepsiburada.com/ara?q=Yorgan',
    );
  });

  test('adds affiliate parameters only to the configured store', () {
    const affiliate = AffiliateConfig(
      params: {ShoppingSite.hepsiburada: 'ref=abc&q=ignored'},
    );

    final hepsiburada = priceSearchUri(
      ShoppingSite.hepsiburada,
      'Yorgan',
      affiliate: affiliate,
    );
    expect(hepsiburada.queryParameters, {'ref': 'abc', 'q': 'Yorgan'});

    final trendyol = priceSearchUri(
      ShoppingSite.trendyol,
      'Yorgan',
      affiliate: affiliate,
    );
    expect(trendyol.queryParameters, {'q': 'Yorgan'});
  });

  test('has no affiliate parameters unless given at build time', () {
    expect(AffiliateConfig.fromEnvironment().params, isEmpty);
  });
}
