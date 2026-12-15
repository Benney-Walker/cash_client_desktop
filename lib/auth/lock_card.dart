import 'package:flutter/material.dart';

import 'auth_session.dart';
import 'lock_card_state.dart';

class LockCard extends StatefulWidget {
  const LockCard({
    super.key,
    required this.session,
    this.branchName,
    required this.timeout,
    required this.onUnlock,
    required this.onSignOut,
  });

  final AuthSession session;
  final String? branchName;
  final Duration timeout;
  final Future<String?> Function(String password) onUnlock;
  final VoidCallback onSignOut;

  @override
  State<LockCard> createState() => LockCardState();
}
