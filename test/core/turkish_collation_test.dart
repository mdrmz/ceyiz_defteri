import 'package:ceyiz_defteri/core/utils/turkish_collation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sorts in Turkish alphabetical order', () {
    final names = [
      'Ütü',
      'Zeytinlik',
      'Şifonyer',
      'Çaydanlık',
      'Ocak',
      'Öğütücü',
      'İğne',
      'Ilık',
      'Cezve',
      'Sehpa',
      'Uçak',
      'Halı',
      'Ğ',
      'Gardırop',
    ]..sort(compareTurkish);

    expect(names, [
      'Cezve',
      'Çaydanlık',
      'Gardırop',
      'Ğ',
      'Halı',
      'Ilık',
      'İğne',
      'Ocak',
      'Öğütücü',
      'Sehpa',
      'Şifonyer',
      'Uçak',
      'Ütü',
      'Zeytinlik',
    ]);
  });

  test('ignores case and puts shorter prefixes first', () {
    expect(compareTurkish('çay', 'Çay takımı'), lessThan(0));
    expect(compareTurkish('bardak', 'Bornoz'), lessThan(0));
    expect(compareTurkish('IŞIK', 'ışık'), isNot(0));
    expect(turkishLowerCase('IŞIK'), 'ışık');
  });
}
