import 'package:flutter/foundation.dart';

import '../branches/branch.dart';
import '../common/dates.dart';
import 'staff_role_option.dart';

/// What the Add staff steps collect, sent to `POST /api/staff/v1/add-staff`.
///
/// There's no password: the backend generates a default one and the staff
/// member sets their own through password reset (owner decision 15 November
/// 2026, recorded for the backend in CASH_CLIENT_DESKTOP.md section 16).
@immutable
class NewStaff {
  const NewStaff({
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.email,
    required this.residentialAddress,
    required this.roles,
    required this.branch,
  });

  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String email;
  final String residentialAddress;
  final Set<StaffRoleOption> roles;
  final Branch branch;

  String get fullName => [firstName, middleName, lastName]
      .whereType<String>()
      .where((part) => part.isNotEmpty)
      .join(' ');

  /// Roles in a fixed order, for display and for the request.
  List<StaffRoleOption> get orderedRoles =>
      StaffRoleOption.values.where(roles.contains).toList();

  Map<String, Object?> toJson() => {
        'firstName': firstName,
        // The backend stores a blank middle name itself when none is sent.
        if (middleName != null && middleName!.isNotEmpty)
          'middleName': middleName,
        'lastName': lastName,
        'dateOfBirth': isoDate(dateOfBirth),
        'phoneNumber': phoneNumber,
        'email': email,
        'residentialAddress': residentialAddress,
        'roles': [for (final role in orderedRoles) role.backendName],
        'branchId': branch.id,
      };
}
