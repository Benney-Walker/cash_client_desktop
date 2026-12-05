import 'dart:math';

/// A [Random] that always gives the same value, so the scheduler's offset is
/// known in tests.
class FixedRandom implements Random {
  FixedRandom(this.value);

  final int value;

  @override
  int nextInt(int max) => value < max ? value : max - 1;

  @override
  double nextDouble() => 0;

  @override
  bool nextBool() => false;
}
