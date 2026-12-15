import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';

/// A handed-in day in the collections report
/// (`CollectorCollectionsReport.Submission`).
@immutable
class HandoverRow {
  const HandoverRow({
    required this.collectorName,
    required this.expected,
    required this.status,
    this.submittedAt,
    this.counted,
    this.surplus,
    this.approvedBy,
  });

  final DateTime? submittedAt;
  final String collectorName;
  final Money expected;
  final Money? counted;
  final Money? surplus;

  /// `SUBMITTED` or `APPROVED`.
  final String status;
  final String? approvedBy;

  bool get approved => status == 'APPROVED';

  static HandoverRow? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final expected = Money.fromJson(json['expected']);
    if (expected == null) return null;
    return HandoverRow(
      submittedAt: DateTime.tryParse(jsonText(json['submittedAt']) ?? ''),
      collectorName: jsonText(json['collectorName']) ?? jsonText(json['collectorStaffId']) ?? '—',
      expected: expected,
      counted: Money.fromJson(json['counted']),
      surplus: Money.fromJson(json['surplus']),
      status: jsonText(json['status']) ?? 'SUBMITTED',
      approvedBy: jsonText(json['approvedBy']),
    );
  }
}
