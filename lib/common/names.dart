/// After these a name part starts with a capital again: "ABENA-ADU" gives
/// "Abena-Adu", "O'NEIL" gives "O'Neil" and "K.B." stays "K.B.".
const String _namePartSeparators = "-'.";

/// The backends save staff, branch and credit union names in capitals
/// ("KOFI MENSAH", "TARKWA"); the app shows them in title case ("Kofi
/// Mensah", "Tarkwa"). Display only (owner decision, 23 December 2026). A
/// word that already has small letters is left as typed, so "McDonald"
/// stays as it is.
String displayName(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .map(_titleCaseIfCapitals)
    .join(' ');

String _titleCaseIfCapitals(String word) {
  if (word != word.toUpperCase()) {
    return word;
  }
  final titled = StringBuffer();
  var startsPart = true;
  for (final letter in word.split('')) {
    titled.write(startsPart ? letter.toUpperCase() : letter.toLowerCase());
    startsPart = _namePartSeparators.contains(letter);
  }
  return titled.toString();
}

/// Up to two initials for an avatar: "KOFI MENSAH" gives "KM", "EFUA"
/// gives "E". Uses the first and last names, so middle names don't push
/// the surname out.
String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
  if (parts.isEmpty) return '?';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}
