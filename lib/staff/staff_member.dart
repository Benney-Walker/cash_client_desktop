import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/dates.dart';
import '../common/names.dart';
import 'staff_account_status.dart';
import 'staff_role_option.dart';

/// A staff member as the backend sends them (`StaffResponse`).
@immutable
class StaffMember {
  const StaffMember({
    required this.staffId,
    required this.firstName,
    required this.lastName,
    required this.roles,
    this.middleName,
    this.dateOfBirth,
    this.phoneNumber,
    this.email,
    this.residentialAddress,
    this.branchId,
    this.branchName,
    this.status,
    this.lockedAt,
    this.deviceRegisteredAt,
  });

  final String staffId;
  final String firstName;

  /// The backend stores a blank middle name as a space; that reads as none.
  final String? middleName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String? phoneNumber;
  final String? email;
  final String? residentialAddress;
  final String? branchId;
  final String? branchName;
  final StaffAccountStatus? status;
  final Set<StaffRoleOption> roles;

  /// When 5 wrong passwords locked the account; null when it isn't locked.
  final DateTime? lockedAt;

  /// When a collector's phone was registered; null when none is.
  final DateTime? deviceRegisteredAt;

  /// For display, in title case. The parts stay as stored, for editing.
  String get fullName => displayName([firstName, middleName, lastName]
      .whereType<String>()
      .where((part) => part.isNotEmpty)
      .join(' '));

  bool get isLocked => lockedAt != null;
  bool get isActive => status == StaffAccountStatus.active;
  bool get isCollector => roles.contains(StaffRoleOption.collector);
  bool get hasRegisteredPhone => deviceRegisteredAt != null;

  /// Roles in a fixed order, for display.
  List<StaffRoleOption> get orderedRoles =>
      StaffRoleOption.values.where(roles.contains).toList();

  String get rolesLabel => orderedRoles.map((r) => r.label).join(' and ');

  /// The phone number in the local form the edit form and the backend's
  /// check expect (0 and 9 digits), whether it's stored that way or as
  /// +233.
  String get localPhoneNumber {
    final phone = (phoneNumber ?? '').replaceAll(' ', '');
    if (phone.startsWith('+233') && phone.length == 13) {
      return '0${phone.substring(4)}';
    }
    return phone;
  }

  /// This record with no registered phone, for after a release when the
  /// record couldn't be read back.
  StaffMember withoutRegisteredPhone() => StaffMember(
        staffId: staffId,
        firstName: firstName,
        middleName: middleName,
        lastName: lastName,
        dateOfBirth: dateOfBirth,
        phoneNumber: phoneNumber,
        email: email,
        residentialAddress: residentialAddress,
        branchId: branchId,
        branchName: branchName,
        status: status,
        roles: roles,
        lockedAt: lockedAt,
      );

  static StaffMember? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['staffId']);
    final first = jsonText(json['firstName']);
    final last = jsonText(json['lastName']);
    if (id == null || first == null || last == null) return null;
    final roles = json['roles'];
    return StaffMember(
      staffId: id,
      firstName: first,
      middleName: jsonText(json['middleName']),
      lastName: last,
      dateOfBirth: parseIsoDate(jsonText(json['dateOfBirth']) ?? ''),
      phoneNumber: jsonText(json['phoneNumber']),
      email: jsonText(json['email']),
      residentialAddress: jsonText(json['residentialAddress']),
      branchId: jsonText(json['branchId']),
      branchName: jsonName(json['branchName']),
      status: StaffAccountStatus.parse(json['status']),
      roles: {
        if (roles is List)
          for (final r in StaffRoleOption.values)
            if (roles.contains(r.backendName)) r,
      },
      lockedAt: DateTime.tryParse(jsonText(json['lockedAt']) ?? ''),
      deviceRegisteredAt:
          DateTime.tryParse(jsonText(json['deviceRegisteredAt']) ?? ''),
    );
  }
}
