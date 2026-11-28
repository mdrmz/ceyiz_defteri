import 'package:intl/intl.dart';

/// Amounts are stored as integer kuruş (1 TL = 100 kuruş) to avoid
/// floating point rounding errors.
final NumberFormat _tryFormat = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 2,
);

String formatKurus(int kurus) => _tryFormat.format(kurus / 100);

/// Parses an amount typed in Turkish lira into kuruş.
///
/// Accepts "1250", "1250,5", "1.250,50" and "1250.50". Returns null for
/// empty or invalid input, negative amounts and more than two decimals.
int? parseLiraToKurus(String input) {
  var text = input.trim().replaceAll(' ', '').replaceAll('₺', '');
  if (text.isEmpty) return null;

  final lastComma = text.lastIndexOf(',');
  final lastDot = text.lastIndexOf('.');
  if (lastComma >= 0) {
    // Turkish style: dots group thousands, the comma marks decimals.
    if (lastDot > lastComma) return null;
    text = text.replaceAll('.', '').replaceFirst(',', '.');
  } else if (lastDot >= 0) {
    // "1.250" groups thousands; "12.5" or "12.50" has decimals.
    final decimals = text.length - lastDot - 1;
    if ('.'.allMatches(text).length > 1 || decimals == 3) {
      text = text.replaceAll('.', '');
    }
  }

  final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
  if (match == null) return null;
  final lira = int.parse(match.group(1)!);
  final fraction = (match.group(2) ?? '').padRight(2, '0');
  return lira * 100 + int.parse(fraction);
}

/// Formats kuruş for an input field, such as "1250,50" or "1250".
String kurusToInput(int kurus) {
  final lira = kurus ~/ 100;
  final rest = kurus % 100;
  return rest == 0 ? '$lira' : '$lira,${rest.toString().padLeft(2, '0')}';
}
