import 'package:ceyiz_defteri/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats kuruş as Turkish lira', () {
    expect(formatKurus(1234550), '₺12.345,50');
    expect(formatKurus(0), '₺0,00');
  });

  group('parseLiraToKurus', () {
    test('parses whole and decimal amounts', () {
      expect(parseLiraToKurus('1250'), 125000);
      expect(parseLiraToKurus('1250,5'), 125050);
      expect(parseLiraToKurus('1.250,50'), 125050);
      expect(parseLiraToKurus('1250.50'), 125050);
      expect(parseLiraToKurus('1.250'), 125000);
      expect(parseLiraToKurus('1.250.000'), 125000000);
      expect(parseLiraToKurus(' ₺ 99,90 '), 9990);
      expect(parseLiraToKurus('0'), 0);
    });

    test('rejects invalid input', () {
      expect(parseLiraToKurus(''), isNull);
      expect(parseLiraToKurus('abc'), isNull);
      expect(parseLiraToKurus('-5'), isNull);
      expect(parseLiraToKurus('1,234'), isNull);
      expect(parseLiraToKurus('1,250.50'), isNull);
      expect(parseLiraToKurus('1,2,3'), isNull);
    });
  });

  test('kurusToInput round-trips with parseLiraToKurus', () {
    expect(kurusToInput(125050), '1250,50');
    expect(kurusToInput(125000), '1250');
    expect(kurusToInput(5), '0,05');
    for (final value in [0, 5, 99, 100, 125050, 99999999]) {
      expect(parseLiraToKurus(kurusToInput(value)), value);
    }
  });
}
