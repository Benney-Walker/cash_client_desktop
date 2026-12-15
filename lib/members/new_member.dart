import 'package:flutter/foundation.dart';

import '../branches/branch.dart';
import '../common/dates.dart';
import 'member_account_type.dart';

/// What the Register member steps collect, sent to
/// `POST /api/member/v1/add-member` (`MemberDetails`).
@immutable
class NewMember {
  const NewMember({
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.residentialAddress,
    required this.occupation,
    required this.accountType,
    required this.branch,
  });

  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String residentialAddress;
  final String occupation;
  final MemberAccountType accountType;
  final Branch branch;

  String get fullName => [firstName, middleName, lastName]
      .whereType<String>()
      .where((part) => part.isNotEmpty)
      .join(' ');

  /// The request body. [idempotencyKey] is the same on every retry of one
  /// registration, so a retry after a dropped connection can't register the
  /// member twice (backend support requested in CASH_CLIENT_DESKTOP.md
  /// section 17; until then the backend ignores the field).
  Map<String, Object?> toJson({required String idempotencyKey}) => {
        'firstName': firstName,
        if (middleName != null && middleName!.isNotEmpty)
          'middleName': middleName,
        'lastName': lastName,
        // MemberDetails calls it `dob`, parsed as yyyy-MM-dd.
        'dob': isoDate(dateOfBirth),
        'phoneNumber': phoneNumber,
        'residentialAddress': residentialAddress,
        'occupation': occupation,
        'accountType': accountType.backendName,
        'branchId': branch.id,
        'idempotencyKey': idempotencyKey,
      };
}
