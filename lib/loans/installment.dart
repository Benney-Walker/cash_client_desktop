import 'package:flutter/foundation.dart';

import '../api/json_values.dart';
import '../common/money.dart';
import 'installment_status.dart';

@immutable
class Installment {
  const Installment({
    required this.number,
    required this.dueDate,
    required this.amount,
    required this.paid,
    required this.remaining,
    required this.status,
  });

  final int number;
  final DateTime dueDate;
  final Money amount;
  final Money paid;
  final Money remaining;
  final InstallmentStatus status;

  static Installment? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final number = json['number'];
    final due = DateTime.tryParse(jsonText(json['dueDate']) ?? '');
    final amount = Money.fromJson(json['amount']);
    final status = InstallmentStatus.parse(json['status']);
    if (number is! int || due == null || amount == null || status == null) {
      return null;
    }
    return Installment(
      number: number,
      dueDate: due,
      amount: amount,
      paid: Money.fromJson(json['paid']) ?? Money.zero,
      remaining: Money.fromJson(json['remaining']) ?? Money.zero,
      status: status,
    );
  }
}
