import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../members/member_models.dart' show KycDocumentType;
import 'kyc_review_status.dart';

/// One member's ID document record (`KycRecordResponse`).
@immutable
class KycRecord {
  const KycRecord({
    required this.memberId,
    required this.memberName,
    required this.status,
    this.documentType,
    this.idNumber,
    this.reason,
    this.automatic = false,
    this.reviewedBy,
    this.registeredBy,
    this.submittedAt,
    this.verifiedAt,
  });

  final String memberId;
  final String memberName;
  final KycReviewStatus status;
  final KycDocumentType? documentType;
  final String? idNumber;

  /// Why it was rejected. Records from before 24 December 2026 may hold
  /// the removed automatic check's note on why it needed review.
  final String? reason;

  /// True when the removed automatic check verified it, before 24
  /// December 2026 (`verificationMethod` AUTOMATED).
  final bool automatic;
  final String? reviewedBy;
  final String? registeredBy;
  final DateTime? submittedAt;
  final DateTime? verifiedAt;

  static KycRecord? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['memberId']);
    final status = KycReviewStatus.parse(json['status']);
    if (id == null || status == null) return null;
    final name = [jsonText(json['firstName']), jsonText(json['lastName'])]
        .whereType<String>()
        .join(' ');
    final type = json['documentType'];
    return KycRecord(
      memberId: id,
      memberName: name.isEmpty ? 'Member' : name,
      status: status,
      documentType:
          KycDocumentType.values.where((t) => t.backendName == type).firstOrNull,
      idNumber: jsonText(json['idNumber']),
      reason: jsonText(json['reason']),
      automatic: json['verificationMethod'] == 'AUTOMATED',
      reviewedBy: jsonText(json['reviewedByStaffId']),
      registeredBy: jsonText(json['registeredByStaffId']),
      submittedAt: DateTime.tryParse(jsonText(json['submittedAt']) ?? ''),
      verifiedAt: DateTime.tryParse(jsonText(json['verifiedAt']) ?? ''),
    );
  }
}
