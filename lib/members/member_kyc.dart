import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'kyc_state.dart';
import 'member_models.dart';

/// The member's ID document status, from `GET /api/v1/members/{id}/kyc`.
@immutable
class MemberKyc {
  const MemberKyc({
    required this.state,
    required this.canUpload,
    this.documentType,
    this.rejectionReason,
  });

  /// No ID document yet (the backend answers 404 `KYC_RECORD_NOT_FOUND`).
  /// Any staff member may upload the first one.
  static const notSubmitted =
      MemberKyc(state: KycState.notSubmitted, canUpload: true);

  final KycState state;

  /// The backend's rule for the signed-in staff member: no document yet,
  /// or rejected and they registered the member.
  final bool canUpload;
  final KycDocumentType? documentType;
  final String? rejectionReason;

  /// Reads the backend's ID record (`KycRecordResponse`). A rejected
  /// document may be re-uploaded only by the staff member who registered
  /// the member, so [signedInStaffId] is compared with
  /// `registeredByStaffId`. Null for a body the app can't read.
  static MemberKyc? fromRecord(
    Object? json, {
    required String signedInStaffId,
  }) {
    if (json is! Map<String, dynamic>) return null;
    final state = KycState.parse(json['status']);
    if (state == null) return null;
    final type = json['documentType'];
    final registeredBy = jsonTextAsSent(json['registeredByStaffId']);
    return MemberKyc(
      state: state,
      canUpload: state == KycState.rejected &&
          registeredBy != null &&
          registeredBy == signedInStaffId,
      documentType: KycDocumentType.values
          .where((t) => t.backendName == type)
          .firstOrNull,
      rejectionReason:
          state == KycState.rejected ? jsonTextAsSent(json['reason']) : null,
    );
  }
}
