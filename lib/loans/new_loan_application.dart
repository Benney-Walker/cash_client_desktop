import 'package:flutter/foundation.dart';

import '../common/money.dart';

/// What an application sends (`LoanApplicationRequest`).
@immutable
class NewLoanApplication {
  const NewLoanApplication({
    required this.memberId,
    required this.productId,
    required this.amount,
    required this.termMonths,
    this.guarantorMemberIds = const [],
    this.purpose,
  });

  final String memberId;
  final int productId;
  final Money amount;
  final int termMonths;
  final List<String> guarantorMemberIds;
  final String? purpose;

  Map<String, Object?> toJson() => {
        'memberId': memberId,
        'productId': productId,
        'amount': amount.toJson(),
        'termMonths': termMonths,
        'guarantorMemberIds': guarantorMemberIds,
        if (purpose != null && purpose!.isNotEmpty) 'purpose': purpose,
      };
}
