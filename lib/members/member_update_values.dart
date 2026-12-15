import 'package:flutter/foundation.dart';

import '../api/json_values.dart';

/// Phone, address and occupation at one moment: the member's current values
/// or the proposed ones.
@immutable
class MemberUpdateValues {
  const MemberUpdateValues({
    this.phoneNumber,
    this.residentialAddress,
    this.occupation,
  });

  final String? phoneNumber;
  final String? residentialAddress;
  final String? occupation;

  static MemberUpdateValues fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const MemberUpdateValues();
    return MemberUpdateValues(
      phoneNumber: jsonTextAsSent(json['phoneNumber']),
      residentialAddress: jsonTextAsSent(json['residentialAddress']),
      occupation: jsonTextAsSent(json['occupation']),
    );
  }
}
