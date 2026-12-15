import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import 'kyc_state.dart';
import 'member_models.dart';

/// The member's ID document status, as the backend reports it.
@immutable
class MemberKyc {
  const MemberKyc({
    required this.state,
    required this.canUpload,
    this.documentType,
    this.rejectionReason,
  });

  final KycState state;

  /// The backend's rule for the signed-in staff member: no document yet,
  /// or rejected and they registered the member.
  final bool canUpload;
  final KycDocumentType? documentType;
  final String? rejectionReason;

  static MemberKyc? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final state = KycState.parse(json['status']);
    if (state == null) return null;
    final type = json['documentType'];
    return MemberKyc(
      state: state,
      canUpload: json['canUpload'] == true,
      documentType: KycDocumentType.values
          .where((t) => t.backendName == type)
          .firstOrNull,
      rejectionReason: jsonTextAsSent(json['rejectionReason']),
    );
  }
}
