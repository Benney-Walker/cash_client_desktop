import 'package:flutter/material.dart';

import '../auth/sign_in_panel.dart';
import '../common/gradient_backdrop.dart';
import '../common/gradient_button.dart';
import '../theme/app_status_colors.dart';
import 'setup_banner.dart';
import 'setup_messages.dart';
import 'status_check_outcome.dart';
import 'suspended_screen.dart';

/// Runs "Try again" and says what it found when the credit union is still
/// suspended or the company backend couldn't be reached. When it's active
/// again (or the computer was released) the gate swaps this screen out.
class SuspendedScreenState extends State<SuspendedScreen> {
  static const double formMaxWidth = 380;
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final panelWidth =
              (constraints.maxWidth * 0.44).clamp(440.0, 640.0);
          return Stack(
            children: [
              const Positioned.fill(child: PageGlows()),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: panelWidth,
                child: SignInPanel(subtitle: widget.creditUnionName),
              ),
              Positioned(
                left: panelWidth,
                right: 0,
                top: 0,
                bottom: 0,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 48,
                    ),
                    child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: formMaxWidth),
                      child: _buildMessage(context),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 24,
                bottom: 16,
                child: Text(
                  'Version ${widget.appInfo.versionLabel} · '
                  'Powered by Bynex Labs',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMessage(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final status = AppStatusColors.of(context);
    final notice = _notice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.pause_circle_outline, color: status.warning),
            const SizedBox(width: 8),
            Text(
              'Access suspended',
              style: textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          suspendedMessage,
          key: const Key('suspended.message'),
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Staff were signed out. This computer stays set up and works '
          'again as soon as access is restored.',
          style: textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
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
