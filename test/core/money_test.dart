import 'package:ceyiz_defteri/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formats kuruş as Turkish lira', () {
    expect(formatKurus(1234550), '₺12.345,50');
    expect(formatKurus(0), '₺0,00');
  });
}
