/// Turkish alphabetical order. SQLite compares bytes, which puts Ç, Ğ, İ,
/// Ö, Ş and Ü after Z, so lists are sorted with this in Dart instead.
const _alphabet = 'abcçdefgğhıijklmnoöpqrsştuüvwxyz';

/// Lower-cases [text] the Turkish way ("I" → "ı", "İ" → "i").
String turkishLowerCase(String text) =>
    text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

int _rank(String char) {
  final index = _alphabet.indexOf(char);
  if (index >= 0) return 1000 + index;
  final code = char.codeUnitAt(0);
  // Spaces, digits and ASCII punctuation sort before letters.
  return code < 128 ? code : 2000 + code;
}

/// Compares [a] and [b] in Turkish alphabetical order, ignoring case.
int compareTurkish(String a, String b) {
  final x = turkishLowerCase(a);
  final y = turkishLowerCase(b);
  final length = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < length; i++) {
    final diff = _rank(x[i]) - _rank(y[i]);
    if (diff != 0) return diff;
  }
  if (x.length != y.length) return x.length - y.length;
  return a.compareTo(b);
}
