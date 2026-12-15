import 'package:flutter/material.dart';

import 'auth_session.dart';
import 'brand_panel_layout.dart';
import 'lock_card.dart';
import 'sign_in_panel.dart';

/// The lock (chosen design 04 B): the sign-in layout, with the app hidden
/// behind it until the password is entered.
class LockScreen extends StatelessWidget {
  const LockScreen({
    super.key,
    required this.creditUnionName,
    required this.session,
    this.branchName,
    required this.timeout,
    required this.onUnlock,
    required this.onSignOut,
  });

  final String creditUnionName;
  final AuthSession session;
  final String? branchName;
  final Duration timeout;
  final Future<String?> Function(String password) onUnlock;
  final VoidCallback onSignOut;

  static const String panelMessage =
      'This computer is locked. Your work is kept until you unlock it.';

  @override
  Widget build(BuildContext context) {
    // This sits above the navigator, so it brings its own Overlay (for the
    // text field's selection handles) and Material.
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) => Material(
            key: const Key('lock.screen'),
            color: Theme.of(context).colorScheme.surface,
            child: BrandPanelLayout(
              panel: SignInPanel(
                subtitle: creditUnionName.isEmpty
                    ? SignInPanel.defaultSubtitle
                    : creditUnionName,
                message: panelMessage,
              ),
              footer: const SizedBox.shrink(),
              child: LockCard(
                session: session,
                branchName: branchName,
                timeout: timeout,
                onUnlock: onUnlock,
                onSignOut: onSignOut,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
