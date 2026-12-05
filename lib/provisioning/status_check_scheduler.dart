import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import 'provisioning_controller.dart';
import 'status_check_trigger.dart';

/// Runs the status checks after the first one (Company Backend doc,
/// Part 3.6): every 30 minutes plus a random 0–5 minute offset, when the
/// window comes back after being minimised, and when the PC wakes from
/// sleep. A release is known only to the company backend, so these catch
/// it within about half an hour. Failures stay silent; the next scheduled
/// check tries again.
class StatusCheckScheduler {
  StatusCheckScheduler({
    required ProvisioningController provisioning,
    DateTime Function()? now,
    Random? random,
  })  : _provisioning = provisioning,
        _now = now ?? DateTime.now,
        _random = random ?? Random();

  static const Duration interval = Duration(minutes: 30);

  /// Spreads checks out, so computers that start together don't all call
  /// at once.
  static const Duration maxOffset = Duration(minutes: 5);

  /// How often the scheduler looks at the clock.
  static const Duration tickInterval = Duration(minutes: 1);

  /// A gap this long between ticks means the PC was asleep.
  static const Duration wakeGap = Duration(minutes: 3);

  final ProvisioningController _provisioning;
  final DateTime Function() _now;
  final Random _random;

  Timer? _ticker;
  AppLifecycleListener? _lifecycle;
  DateTime? _lastTick;
  DateTime? _offsetFor;
  Duration _offset = Duration.zero;

  /// Starts the ticker and listens for the window coming back.
  void start() {
    _lastTick = _now();
    _ticker = Timer.periodic(tickInterval, (_) => tick());
    _lifecycle = AppLifecycleListener(onShow: onForeground);
  }

  void dispose() {
    _ticker?.cancel();
    _lifecycle?.dispose();
  }

  /// The window was restored after being hidden or minimised.
  void onForeground() {
    unawaited(_provisioning.checkStatus(StatusCheckTrigger.foreground));
  }

  /// One look at the clock: a wake from sleep, or the 30-minute check
  /// falling due. Public for tests.
  @visibleForTesting
  void tick() {
    final now = _now();
    final lastTick = _lastTick;
    _lastTick = now;
    if (lastTick != null && now.difference(lastTick) >= wakeGap) {
      onForeground();
      return;
    }
    final due = nextDueAt;
    if (due != null && !now.isBefore(due)) {
      unawaited(_provisioning.checkStatus(StatusCheckTrigger.periodic));
    }
  }

  /// When the next 30-minute check falls due, or null before the first
  /// check has finished.
  DateTime? get nextDueAt {
    final last = _provisioning.lastCheckedAt;
    if (last == null) {
      return null;
    }
    if (_offsetFor != last) {
      _offsetFor = last;
      _offset = Duration(
        seconds: _random.nextInt(maxOffset.inSeconds + 1),
      );
    }
    return last.add(interval).add(_offset);
  }
}
