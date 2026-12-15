import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'member_update_status.dart';
import 'member_update_values.dart';

/// One proposed member update (`MemberUpdateProposalResponse`), with the
/// member's current values beside the proposed ones.
@immutable
class MemberUpdateRequestRecord {
  const MemberUpdateRequestRecord({
    required this.requestId,
    required this.memberId,
    required this.memberName,
    required this.status,
    required this.current,
    required this.proposed,
    this.branchName,
    this.requestedBy,
    this.requestedAt,
    this.reviewedBy,
    this.reviewedAt,
    this.rejectionReason,
  });

  final String requestId;
  final String memberId;
  final String memberName;
  final String? branchName;
  final MemberUpdateStatus status;
  final MemberUpdateValues current;
  final MemberUpdateValues proposed;
  final String? requestedBy;
  final DateTime? requestedAt;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final String? rejectionReason;

  /// The fields whose proposed value differs from the current one, as
  /// (label, current, proposed).
  List<(String, String?, String?)> get changes => [
        for (final (label, now, next) in [
          ('Phone number', current.phoneNumber, proposed.phoneNumber),
          ('Address', current.residentialAddress, proposed.residentialAddress),
          ('Occupation', current.occupation, proposed.occupation),
        ])
          if (now != next) (label, now, next),
      ];

  static MemberUpdateRequestRecord? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonTextAsSent(json['requestId']);
    final memberId = jsonTextAsSent(json['memberId']);
    final status = MemberUpdateStatus.parse(json['status']);
    if (id == null || memberId == null || status == null) return null;
    return MemberUpdateRequestRecord(
      requestId: id,
      memberId: memberId,
      memberName: jsonTextAsSent(json['memberName']) ?? 'Member',
      branchName: jsonTextAsSent(json['branchName']),
      status: status,
      current: MemberUpdateValues.fromJson(json['current']),
      proposed: MemberUpdateValues.fromJson(json['proposed']),
      requestedBy: jsonTextAsSent(json['requestedByStaffId']),
      requestedAt: DateTime.tryParse(jsonTextAsSent(json['requestedAt']) ?? ''),
      reviewedBy: jsonTextAsSent(json['reviewedByStaffId']),
      reviewedAt: DateTime.tryParse(jsonTextAsSent(json['reviewedAt']) ?? ''),
      rejectionReason: jsonTextAsSent(json['rejectionReason']),
    );
  }
}
