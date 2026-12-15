import 'package:flutter/foundation.dart';

/// What the audit log is narrowed to. Every filter is optional.
@immutable
class AuditFilter {
  const AuditFilter({
    this.from,
    this.to,
    this.actorStaffId,
    this.action,
    this.targetType,
    this.targetId,
  });

  /// First and last day, both included.
  final DateTime? from;
  final DateTime? to;
  final String? actorStaffId;
  final String? action;
  final String? targetType;
  final String? targetId;

  /// The backend's query: instants, with `to` exclusive, so the last day
  /// counts in full. Days are Accra days, which are UTC days (GMT, no
  /// daylight saving).
  Map<String, String> toQuery() => {
        if (from != null)
          'from': '${_day(from!)}T00:00:00Z',
        if (to != null)
          'to': '${_day(to!.add(const Duration(days: 1)))}T00:00:00Z',
        if (actorStaffId != null && actorStaffId!.isNotEmpty)
          'actorStaffId': actorStaffId!,
        if (action != null) 'action': action!,
        if (targetType != null) 'targetType': targetType!,
        if (targetId != null && targetId!.isNotEmpty) 'targetId': targetId!,
      };

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
