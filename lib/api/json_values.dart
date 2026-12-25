// Reading loose JSON values from the backend's answers. Each returns null
// (or zero, where it says so) rather than throwing on a missing or odd
// value, so one bad field doesn't hide a whole record.

import '../common/names.dart';

/// A non-blank string, trimmed; otherwise null.
String? jsonText(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

/// A non-blank string as it was sent (not trimmed); otherwise null.
String? jsonTextAsSent(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

/// First, middle and last names joined with spaces, leaving out the blank
/// ones.
String jsonFullName(Object? first, Object? middle, Object? last) => [
      jsonTextAsSent(first),
      jsonTextAsSent(middle),
      jsonTextAsSent(last),
    ].whereType<String>().join(' ');

/// A staff, branch or credit union name, in title case for display
/// ([displayName]).
String? jsonName(Object? value) {
  final text = jsonText(value);
  return text == null ? null : displayName(text);
}

/// The value in [values] whose backend name ([nameOf]) equals [value], or
/// null when [value] isn't a string or matches none of them.
T? enumByBackendName<T>(
  List<T> values,
  Object? value,
  String Function(T) nameOf,
) {
  if (value is! String) {
    return null;
  }
  for (final candidate in values) {
    if (nameOf(candidate) == value) {
      return candidate;
    }
  }
  return null;
}

/// A date and time sent as text.
DateTime? jsonTime(Object? value) =>
    DateTime.tryParse(jsonTextAsSent(value) ?? '');

/// A number sent as a number or as text.
double? jsonDouble(Object? value) => switch (value) {
      num n => n.toDouble(),
      String s => double.tryParse(s),
      _ => null,
    };

/// A whole number, or 0 when it's missing.
int jsonIntOrZero(Object? value) => value is num ? value.toInt() : 0;
