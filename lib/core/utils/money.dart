import 'package:intl/intl.dart';

/// Amounts are stored as integer kuruş (1 TL = 100 kuruş) to avoid
/// floating point rounding errors.
final NumberFormat _tryFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 2,
);

String formatKurus(int kurus) => _tryFormat.format(kurus / 100);
