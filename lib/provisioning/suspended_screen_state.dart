import 'package:flutter/material.dart';

import '../auth/brand_panel_layout.dart';
import '../auth/sign_in_panel.dart';
import '../common/gradient_button.dart';
import 'setup_banner.dart';
import 'setup_messages.dart';
import 'status_check_outcome.dart';
import 'suspended_screen.dart';

/// Runs "Try again" and says what it found when the credit union is still
/// suspended or the company backend couldn't be reached. When it's active
/// again (or the computer was released) the gate swaps this screen out.
class SuspendedScreenState extends State<SuspendedScreen> {
  static const String panelFooter =
      'Bynex Labs connects this computer to your credit union.';
  static const double _iconSize = 28;
  static const double _gap = 20;
  static const String stillSuspendedNotice =
      'Still suspended. Contact Bynex Labs to restore access.';
  static const String unreachableNotice =
      "Couldn't reach Bynex Labs to check. Check your connection and try "
      'again.';

  bool _busy = false;
  String? _notice;

  Future<void> _tryAgain() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    final outcome = await widget.provisioning.retryAfterSuspension();
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _notice = switch (outcome) {
        StatusCheckOutcome.suspended => stillSuspendedNotice,
        StatusCheckOutcome.unreachable => unreachableNotice,
        _ => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('suspended.screen'),
      body: BrandPanelLayout(
        panel: SignInPanel(
          subtitle: widget.creditUnionName,
          footer: panelFooter,
        ),
        footer: Text(
          'Version ${widget.appInfo.versionLabel} · Powered by Bynex Labs',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        child: _buildMessage(context),
      ),
    );
  }

  Widget _buildMessage(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final notice = _notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.pause_circle_outline,
              size: _iconSize,
              color: scheme.primary,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text('Access suspended', style: textTheme.headlineMedium),
            ),
          ],
        ),
        const SizedBox(height: _gap),
        Text(
          suspendedMessage,
          key: const Key('suspended.message'),
          style: textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.5),
        ),
        const SizedBox(height: _gap),
        Text(
          'Staff were signed out. This computer stays set up and works '
          'again as soon as access is restored.',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: _gap),
        if (notice != null) ...[
          SetupBanner(message: notice, isError: false),
          const SizedBox(height: 16),
        ],
        GradientButton(
          key: const Key('suspended.tryAgain'),
          onPressed: _busy ? null : _tryAgain,
          child: Text(_busy ? 'Checking…' : 'Try again'),
        ),
      ],
    );
  }
}
