import 'package:flutter/material.dart';

import 'inactivity_lock.dart';
import 'lock_layer_state.dart';
import 'profile_controller.dart';
import 'session_manager.dart';

/// Wraps the whole app (from `MaterialApp.builder`, above the navigator) to
/// watch for activity while someone is signed in and, once [lock] trips,
/// cover everything, dialogs included, with the lock card (option L1).
///
/// While locked, the app underneath can't be clicked, focused or read by
/// screen readers. Unlocking signs in again with the same staff ID, so it
/// also gets fresh tokens.
class LockLayer extends StatefulWidget {
  const LockLayer({
    super.key,
    required this.sessions,
    this.profile,
    required this.lock,
    required this.child,
    this.creditUnionName = '',
  });

  final SessionManager sessions;

  /// For the branch on the lock card.
  final ProfileController? profile;
  final InactivityLock lock;
  final Widget child;

  /// The headline on the lock's brand panel.
  final String creditUnionName;

  @override
  State<LockLayer> createState() => LockLayerState();
}
