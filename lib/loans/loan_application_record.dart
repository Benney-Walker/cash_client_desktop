import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import 'loan_application_status.dart';

/// A loan application (`LoanApplicationResponse`).
@immutable
class LoanApplicationRecord {
  const LoanApplicationRecord({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.productId,
    required this.productName,
    required this.requestedAmount,
    required this.termMonths,
    required this.status,
    this.branchName,
    this.approvedAmount,
    this.purpose,
    this.rejectionReason,
    this.appliedBy,
    this.reviewedBy,
    this.createdAt,
    this.reviewedAt,
    this.guarantors = const [],
    this.loanId,
  });

  final String id;
  final String memberId;
  final String memberName;
  final String? branchName;
  final int productId;
  final String productName;
  final Money requestedAmount;
  final int termMonths;
  final Money? approvedAmount;
  final String? purpose;
  final LoanApplicationStatus status;
  final String? rejectionReason;
  final String? appliedBy;
  final String? reviewedBy;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  /// Names of the guarantors. Only the single-application read includes
  /// them; lists leave them out.
  final List<String> guarantors;
  final String? loanId;

  static LoanApplicationRecord? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['id']);
    final memberId = jsonText(json['memberId']);
    final productId = json['productId'];
    final amount = Money.fromJson(json['requestedAmount']);
    final term = json['termMonths'];
    final status = LoanApplicationStatus.parse(json['status']);
    if (id == null ||
        memberId == null ||
        productId is! int ||
        amount == null ||
        term is! int ||
        status == null) {
      return null;
    }
    final guarantors = json['guarantors'];
    return LoanApplicationRecord(
      id: id,
      memberId: memberId,
      memberName: jsonText(json['memberName']) ?? 'Member',
      branchName: jsonName(json['branchName']),
      productId: productId,
      productName: jsonText(json['productName']) ?? 'Loan',
      requestedAmount: amount,
      termMonths: term,
      approvedAmount: Money.fromJson(json['approvedAmount']),
      purpose: jsonText(json['purpose']),
      status: status,
      rejectionReason: jsonText(json['rejectionReason']),
      appliedBy: jsonText(json['appliedBy']),
      reviewedBy: jsonText(json['reviewedBy']),
      createdAt: DateTime.tryParse(jsonText(json['createdAt']) ?? ''),
      reviewedAt: DateTime.tryParse(jsonText(json['reviewedAt']) ?? ''),
      guarantors: [
        if (guarantors is List)
          for (final g in guarantors)
            if (g is Map && jsonText(g['name']) != null) jsonText(g['name'])!,
      ],
      loanId: jsonText(json['loanId']),
    );
  }
}
