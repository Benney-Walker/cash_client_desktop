import 'package:flutter/foundation.dart';

import 'json_text.dart';
import 'member_account_summary.dart';
import 'membership_status.dart';

/// One search or list result (`MemberSummaryResponse`). For another
/// branch's member an Agent gets no phone number.
@immutable
class MemberSummary {
  const MemberSummary({
    required this.memberId,
    required this.fullName,
    this.phoneNumber,
    this.branchId,
    this.branchName,
    this.status,
    this.accounts = const [],
  });

  final String memberId;
  final String fullName;
  final String? phoneNumber;
  final String? branchId;
  final String? branchName;
  final MembershipStatus? status;
  final List<MemberAccountSummary> accounts;

  static MemberSummary? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['memberId']);
    final name =
        jsonFullName(json['firstName'], json['middleName'], json['lastName']);
    if (id == null || name.isEmpty) return null;
    final accounts = json['accounts'];
    return MemberSummary(
      memberId: id,
      fullName: name,
      phoneNumber: jsonText(json['phoneNumber']),
      branchId: jsonText(json['branchId']),
      branchName: jsonText(json['branchName']),
      status: MembershipStatus.parse(json['membershipStatus']),
      accounts: accounts is List
          ? accounts
              .map(MemberAccountSummary.fromJson)
              .whereType<MemberAccountSummary>()
              .toList()
          : const [],
    );
  }
}
