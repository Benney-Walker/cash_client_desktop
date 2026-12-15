/// A JSON value as text: the string when it has something other than
/// spaces in it, otherwise null.
String? jsonText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

/// First, middle and last names from JSON joined with spaces, leaving out
/// the empty ones.
String jsonFullName(Object? first, Object? middle, Object? last) => [
      jsonText(first),
      jsonText(middle),
      jsonText(last),
    ].whereType<String>().join(' ');
