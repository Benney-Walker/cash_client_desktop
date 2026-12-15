/// One part of the dashboard as it loads.
class Slot<T> {
  T? value;
  Object? error;
  bool loading = false;
  int run = 0;
}
