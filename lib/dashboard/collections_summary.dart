import 'package:flutter/foundation.dart';

import '../common/money.dart';

/// The collector collections report's totals (`CollectorCollectionsReport`).
@immutable
class CollectionsSummary {
  const CollectionsSummary({
    required this.collected,
    required this.expected,
    required this.counted,
    required this.surplus,
  });

  /// What collectors recorded in the field.
  final Money collected;

  /// What their handed-in days expected, and what the office counted.
  final Money expected;
  final Money counted;
  final Money surplus;

  static CollectionsSummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final collected = Money.fromJson(json['collected']);
    if (collected == null) return null;
    return CollectionsSummary(
      collected: collected,
      expected: Money.fromJson(json['expected']) ?? Money.zero,
      counted: Money.fromJson(json['counted']) ?? Money.zero,
      surplus: Money.fromJson(json['surplus']) ?? Money.zero,
    );
  }
}
