import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'report_models.dart';

/// One audit log entry (`AuditLogEntryResponse`).
@immutable
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.occurredAt,
    required this.action,
    this.actorStaffId,
    this.targetType,
    this.targetId,
    this.details,
  });

  final int id;

  /// In UTC, as the backend sends it (an instant); shown in local time.
  final DateTime occurredAt;
  final String action;

  /// Null for the system's own actions and unverified sign-in attempts.
  final String? actorStaffId;
  final String? targetType;
  final String? targetId;
  final String? details;

  String get actionLabel => auditActionLabels[action] ?? action;

  String? get targetLabel {
    final type = targetType;
    if (type == null) return null;
    final name = auditTargetLabels[type] ?? type;
    return targetId == null ? name : '$name $targetId';
  }

  static AuditEntry? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = json['id'];
    final at = DateTime.tryParse(jsonText(json['occurredAt']) ?? '');
    final action = jsonText(json['action']);
    if (id is! num || at == null || action == null) return null;
    return AuditEntry(
      id: id.toInt(),
      occurredAt: at,
      action: action,
      actorStaffId: jsonText(json['actorStaffId']),
      targetType: jsonText(json['targetType']),
      targetId: jsonText(json['targetId']),
      details: jsonText(json['details']),
    );
  }
}
