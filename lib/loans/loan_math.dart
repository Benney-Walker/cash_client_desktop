// The loan arithmetic shared by the loan models, matching the backend's
// LoanRules.

/// [value] ÷ [by], rounded half up (both positive).
int divideHalfUp(int value, int by) => (value * 2 + by) ~/ (by * 2);

/// A percentage from the backend (24.50) in hundredths (2450).
int? percentHundredths(Object? value) => switch (value) {
      num n => (n * 100).round(),
      String s => num.tryParse(s) == null ? null : (num.parse(s) * 100).round(),
      _ => null,
    };

/// 2450 → "24.5", 2400 → "24".
String percentLabel(int hundredths) {
  final whole = hundredths ~/ 100;
  final rest = hundredths % 100;
  if (rest == 0) {
    return '$whole';
  }
  final decimals =
      rest.toString().padLeft(2, '0').replaceAll(RegExp(r'0$'), '');
  return '$whole.$decimals';
}
