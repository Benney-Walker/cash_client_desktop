import 'package:flutter/foundation.dart';

import '../common/money.dart';
import 'denomination.dart';

/// How many of each note and coin were counted.
@immutable
class CashCount {
  const CashCount([this.counts = const {}]);

  final Map<Denomination, int> counts;

  int countOf(Denomination d) => counts[d] ?? 0;

  CashCount withCount(Denomination d, int count) =>
      CashCount({...counts, d: count < 0 ? 0 : count});

  Money subtotal(Denomination d) => Money.pesewas(d.pesewas * countOf(d));

  Money get total => Money.pesewas(
        Denomination.values.fold(0, (sum, d) => sum + d.pesewas * countOf(d)),
      );

  bool get isEmpty => counts.values.every((c) => c == 0);
}
