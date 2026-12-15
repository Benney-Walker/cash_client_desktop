import 'package:flutter/foundation.dart';

/// A member's contact details that staff can change: phone number,
/// residential address and occupation (`MemberUpdateRequest`). Administrators
/// save them directly; Agents send them as a request an Administrator
/// approves (owner decision 24 November 2026).
@immutable
class MemberContactUpdate {
  const MemberContactUpdate({
    required this.phoneNumber,
    required this.residentialAddress,
    required this.occupation,
  });

  final String phoneNumber;
  final String residentialAddress;
  final String occupation;

  Map<String, Object?> toJson() => {
        'phoneNumber': phoneNumber,
        'residentialAddress': residentialAddress,
        'occupation': occupation,
      };

  /// Same rule as Register member: 10 digits starting with 0.
  static final phonePattern = RegExp(r'^0\d{9}$');
}
