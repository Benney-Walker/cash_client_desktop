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
