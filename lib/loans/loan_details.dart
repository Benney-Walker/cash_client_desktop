import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import 'installment.dart';
import 'installment_status.dart';
import 'loan_math.dart';

/// A loan that was paid out (`LoanResponse`), with its installments when
/// read on its own.
@immutable
class LoanDetails {
  const LoanDetails({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.productName,
    required this.amount,
    required this.totalToRepay,
    required this.termMonths,
    required this.closed,
    required this.paid,
    required this.outstanding,
    required this.overdue,
    this.accountNumber,
    this.ratePercent,
    this.totalInterest,
    this.processingFee,
    this.disbursementDate,
    this.maturityDate,
    this.installments = const [],
  });

  final String id;
  final String memberId;
  final String memberName;
  final String productName;
  final String? accountNumber;
  final Money amount;
  final String? ratePercent;
  final Money? totalInterest;
  final Money totalToRepay;
  final Money? processingFee;
  final int termMonths;
  final DateTime? disbursementDate;
  final DateTime? maturityDate;

  /// `CLOSED_PAID`: every installment is paid.
  final bool closed;
  final Money paid;
  final Money outstanding;
  final Money overdue;
  final List<Installment> installments;

  Installment? get nextDue => installments
      .where((i) => i.status != InstallmentStatus.paid)
      .firstOrNull;

  static LoanDetails? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonText(json['id']);
    final memberId = jsonText(json['memberId']);
    final amount = Money.fromJson(json['amount']);
    final total = Money.fromJson(json['totalToRepay']);
    final term = json['termMonths'];
    if (id == null || memberId == null || amount == null || total == null) {
      return null;
    }
    final installments = json['installments'];
    final rate = json['interestRatePercent'];
    return LoanDetails(
      id: id,
      memberId: memberId,
      memberName: jsonText(json['memberName']) ?? 'Member',
      productName: jsonText(json['productName']) ?? 'Loan',
      accountNumber: jsonText(json['accountNumber']),
      amount: amount,
      ratePercent: rate is num ? percentLabel((rate * 100).round()) : null,
      totalInterest: Money.fromJson(json['totalInterest']),
      totalToRepay: total,
      processingFee: Money.fromJson(json['processingFee']),
      termMonths: term is int ? term : 0,
      disbursementDate:
          DateTime.tryParse(jsonText(json['disbursementDate']) ?? ''),
      maturityDate: DateTime.tryParse(jsonText(json['maturityDate']) ?? ''),
      closed: json['status'] == 'CLOSED_PAID',
      paid: Money.fromJson(json['paid']) ?? Money.zero,
      outstanding: Money.fromJson(json['outstanding']) ?? Money.zero,
      overdue: Money.fromJson(json['overdue']) ?? Money.zero,
      installments: [
        if (installments is List)
          ...installments.map(Installment.fromJson).whereType<Installment>(),
      ],
    );
  }
}
