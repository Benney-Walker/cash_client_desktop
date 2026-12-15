import 'package:flutter/foundation.dart';

import '../common/dates.dart';

/// The editable profile, sent to `PUT /api/staff/v1/update-staff/{id}`
/// (`StaffUpdateRequest`). The branch and roles aren't part of it.
@immutable
class StaffProfileUpdate {
  const StaffProfileUpdate({
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.dateOfBirth,
    required this.phoneNumber,
    required this.email,
    required this.residentialAddress,
  });

  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime dateOfBirth;
  final String phoneNumber;
  final String email;
  final String residentialAddress;

  Map<String, Object?> toJson() => {
        'firstName': firstName,
        if (middleName != null && middleName!.isNotEmpty)
          'middleName': middleName,
        'lastName': lastName,
        'dateOfBirth': isoDate(dateOfBirth),
        'phoneNumber': phoneNumber,
        'email': email,
        'residentialAddress': residentialAddress,
      };
}
