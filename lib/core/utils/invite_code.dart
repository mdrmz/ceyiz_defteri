import 'dart:math';

/// Invite codes: six characters without look-alikes (0/O, 1/I/L), shown
/// as two groups of three such as "KX7-29P".
abstract final class InviteCode {
  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const length = 6;

  static String generate([Random? random]) {
    final r = random ?? Random.secure();
    return String.fromCharCodes([
      for (var i = 0; i < length; i++)
        alphabet.codeUnitAt(r.nextInt(alphabet.length)),
    ]);
  }

  /// "kx7 29p" or "KX7-29P" becomes "KX729P". Returns null when the input
  /// cannot be a code.
  static String? normalize(String input) {
    final code = input.toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
    if (code.length != length) return null;
    for (final c in code.split('')) {
      if (!alphabet.contains(c)) return null;
    }
    return code;
  }

  static String format(String code) => code.length == length
      ? '${code.substring(0, 3)}-${code.substring(3)}'
      : code;
}
