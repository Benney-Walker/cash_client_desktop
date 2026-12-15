import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../api/paged.dart';
import 'member_account_summary.dart';
import 'member_kyc.dart';
import 'member_models.dart';
import 'member_summary.dart';
import 'membership_status.dart';

export '../api/paged.dart';
export 'account_state.dart';
export 'kyc_state.dart';
export 'member_account_summary.dart';
export 'member_kyc.dart';
export 'member_summary.dart';
export 'membership_status.dart';

T? _byName<T>(List<T> values, Object? value, String Function(T) name) {
  if (value is! String) return null;
  for (final v in values) {
    if (name(v) == value) return v;
  }
  return null;
}

/// One page of member search results.
typedef MemberSearchPage = PagedResult<MemberSummary>;

/// A member's details (`GET /api/member/v1/member-details/{id}`).
@immutable
class MemberProfile {
  const MemberProfile({
    required this.memberId,
    required this.fullName,
    required this.accounts,
    required this.limited,
    this.phoneNumber,
    this.dateOfBirth,
    this.residentialAddress,
    this.occupation,
    this.status,
    this.branchName,
    this.registeredBy,
    this.registeredOn,
    this.kyc,
  });

  final String memberId;
  final String fullName;
  final List<MemberAccountSummary> accounts;

  /// The backend sent the limited view (an Agent looking at another
  /// branch's member): name, phone number and accounts only.
  final bool limited;

  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final String? residentialAddress;
  final String? occupation;
  final MembershipStatus? status;
  final String? branchName;
  final String? registeredBy;
  final DateTime? registeredOn;

  /// Null when the backend doesn't report it (not yet built, or a limited
  /// view). The page then offers no upload.
  final MemberKyc? kyc;

  static MemberProfile? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonTextAsSent(json['memberId']);
    final name =
        jsonFullName(json['firstName'], json['middleName'], json['lastName']);
    final accounts = json['accounts'];
    if (id == null || name.isEmpty) return null;
    final limited = json['detailLevel'] == 'LIMITED';
    return MemberProfile(
      memberId: id,
      fullName: name,
      accounts: accounts is List
          ? accounts
              .map(MemberAccountSummary.fromJson)
              .whereType<MemberAccountSummary>()
              .toList()
          : const [],
      limited: limited,
      phoneNumber: jsonTextAsSent(json['phoneNumber']),
      dateOfBirth: parseIsoDate(jsonTextAsSent(json['dateOfBirth']) ?? ''),
      residentialAddress: jsonTextAsSent(json['residentialAddress']),
      occupation: jsonTextAsSent(json['occupation']),
      status: MembershipStatus.parse(json['membershipStatus']),
      branchName: jsonTextAsSent(json['branchName']),
      registeredBy: jsonTextAsSent(json['registeredByStaffId']),
      // createdAt is a LocalDateTime such as 2026-11-16T10:15:30.123.
      registeredOn: DateTime.tryParse(jsonTextAsSent(json['createdAt']) ?? ''),
      kyc: limited ? null : MemberKyc.fromJson(json['kyc']),
    );
  }
}
