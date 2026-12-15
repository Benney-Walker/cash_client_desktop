import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import 'submission_payment.dart';
import 'submission_status.dart';

/// A collector's day, as handed in (`CollectorSubmissionResponse`). The
/// list leaves [payments] empty; the details carry them.
@immutable
class CollectorSubmission {
  const CollectorSubmission({
    required this.submissionId,
    required this.collectorStaffId,
    required this.collectorName,
    required this.status,
    required this.expectedAmount,
    required this.paymentCount,
    this.branchName,
    this.submittedAt,
    this.failedCount = 0,
    this.failedAmount = Money.zero,
    this.countedAmount,
    this.overageAmount,
    this.approvedByStaffId,
    this.approvedAt,
    this.payments = const [],
  });

  final String submissionId;
  final String collectorStaffId;
  final String collectorName;
  final String? branchName;
  final SubmissionStatus status;
  final DateTime? submittedAt;
  final int paymentCount;

  /// The cash the collector should hand in: their completed payments.
  final Money expectedAmount;
  final int failedCount;
  final Money failedAmount;

  /// Set once approved.
  final Money? countedAmount;
  final Money? overageAmount;
  final String? approvedByStaffId;
  final DateTime? approvedAt;
  final List<SubmissionPayment> payments;

  bool get waiting => status == SubmissionStatus.submitted;

  static CollectorSubmission? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final id = jsonTextAsSent(json['submissionId']);
    final status = SubmissionStatus.parse(json['status']);
    final expected = Money.fromJson(json['expectedAmount']);
    if (id == null || status == null || expected == null) return null;
    final payments = json['payments'];
    final count = json['paymentCount'];
    final failed = json['failedCount'];
    return CollectorSubmission(
      submissionId: id,
      collectorStaffId: jsonTextAsSent(json['collectorStaffId']) ?? '',
      collectorName: jsonTextAsSent(json['collectorName']) ?? 'Collector',
      branchName: jsonTextAsSent(json['branchName']),
      status: status,
      submittedAt: jsonTime(json['submittedAt']),
      paymentCount: count is int ? count : 0,
      expectedAmount: expected,
      failedCount: failed is int ? failed : 0,
      failedAmount: Money.fromJson(json['failedAmount']) ?? Money.zero,
      countedAmount: Money.fromJson(json['countedAmount']),
      overageAmount: Money.fromJson(json['overageAmount']),
      approvedByStaffId: jsonTextAsSent(json['approvedByStaffId']),
      approvedAt: jsonTime(json['approvedAt']),
      payments: payments is List
          ? payments
              .map(SubmissionPayment.fromJson)
              .whereType<SubmissionPayment>()
              .toList()
          : const [],
    );
  }
}
