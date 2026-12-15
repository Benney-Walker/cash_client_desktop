import 'package:flutter/foundation.dart';

import 'json_text.dart';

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
      phoneNumber: jsonText(json['phoneNumber']),
      residentialAddress: jsonText(json['residentialAddress']),
      occupation: jsonText(json['occupation']),
    );
  }
}
