import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'dashboard_models.dart';

/// One transaction type's total for the period.
@immutable
class TypeTotal {
  const TypeTotal({
    required this.type,
    required this.count,
    required this.amount,
    required this.fees,
  });

  final String type;
  final int count;
  final Money amount;
  final Money fees;

  String get label => transactionTypeLabel(type);

  static TypeTotal? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final type = json['type'];
    final count = json['count'];
    final amount = Money.fromJson(json['amount']);
    if (type is! String || count is! num || amount == null) return null;
    return TypeTotal(
      type: type,
      count: count.toInt(),
      amount: amount,
      fees: Money.fromJson(json['fees']) ?? Money.zero,
    );
  }
}
