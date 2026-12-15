/// A note or coin in the cash-count helper (owner decision 24 November
/// 2026: every cedi note, plus the 50 and 20 pesewa coins).
enum Denomination {
  cedis200(20000, 'GH₵ 200'),
  cedis100(10000, 'GH₵ 100'),
  cedis50(5000, 'GH₵ 50'),
  cedis20(2000, 'GH₵ 20'),
  cedis10(1000, 'GH₵ 10'),
  cedis5(500, 'GH₵ 5'),
  cedis2(200, 'GH₵ 2'),
  cedis1(100, 'GH₵ 1'),
  pesewas50(50, '50 p'),
  pesewas20(20, '20 p');

  const Denomination(this.pesewas, this.label);

  final int pesewas;
  final String label;
}
