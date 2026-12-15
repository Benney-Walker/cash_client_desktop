import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'collector_day_row.dart';
import 'handover_row.dart';

/// The collector collections report (`CollectorCollectionsReport`).
@immutable
class CollectionsReportData {
  const CollectionsReportData({
    required this.days,
    required this.handovers,
    required this.collected,
    required this.expected,
    required this.counted,
    required this.surplus,
  });

  final List<CollectorDayRow> days;
  final List<HandoverRow> handovers;
  final Money collected;
  final Money expected;
  final Money counted;
  final Money surplus;

  static CollectionsReportData? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final days = json['days'];
    final submissions = json['submissions'];
    if (days is! List || submissions is! List) return null;
    return CollectionsReportData(
      days: days.map(CollectorDayRow.fromJson).whereType<CollectorDayRow>().toList(),
      handovers: submissions.map(HandoverRow.fromJson).whereType<HandoverRow>().toList(),
      collected: Money.fromJson(json['collected']) ?? Money.zero,
      expected: Money.fromJson(json['expected']) ?? Money.zero,
      counted: Money.fromJson(json['counted']) ?? Money.zero,
      surplus: Money.fromJson(json['surplus']) ?? Money.zero,
    );
  }
}
