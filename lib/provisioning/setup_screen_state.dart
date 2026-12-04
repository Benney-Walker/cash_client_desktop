import 'package:flutter/material.dart';

import '../auth/sign_in_panel.dart';
import '../common/gradient_backdrop.dart';
import 'credit_union_config.dart';
import 'provisioning_exception.dart';
import 'provisioning_phase.dart';
import 'setup_code_form.dart';
import 'setup_code_formatter.dart';
import 'setup_done_view.dart';
import 'setup_failed_view.dart';
import 'setup_messages.dart';
import 'setup_screen.dart';

/// Runs the two steps: send the code, then show the credit union the
/// computer was set up for until staff continue to sign-in.
class SetupScreenState extends State<SetupScreen> {
  static const String panelSubtitle = 'Set up this computer';
  static const double formMaxWidth = 380;

  final TextEditingController _code = TextEditingController();
  bool _busy = false;
  bool _retrying = false;
  String? _error;
  CreditUnionConfig? _setUpFor;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final code = SetupCodeFormatter.compact(_code.text);
    if (code.length != SetupCodeFormatter.codeLength) {
      setState(() => _error = 'Enter the 12-character setup code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    CreditUnionConfig? config;
    try {
      config = await widget.provisioning.activate(
        SetupCodeFormatter.grouped(code),
      );
    } on ProvisioningException catch (failed) {
      error = setupErrorMessage(failed.failure);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
      _setUpFor = config;
    });
  }

  Future<void> _retryStart() async {
    setState(() => _retrying = true);
    await widget.provisioning.start();
    if (mounted) {
      setState(() => _retrying = false);
    }
  }

  void _continue() {
    final config = _setUpFor;
    if (config != null) {
      widget.provisioning.finishSetup(config);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('setup.screen'),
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
                child: const SignInPanel(subtitle: panelSubtitle),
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
                      child: _buildStep(),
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
                  key: const Key('setup.footer'),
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

  Widget _buildStep() {
    final provisioning = widget.provisioning;
    final failure = provisioning.startFailure;
    if (provisioning.phase == ProvisioningPhase.failed && failure != null) {
      return SetupFailedView(
        message: startFailureMessage(failure),
        busy: _retrying,
        onRetry: _retryStart,
      );
    }
    final setUpFor = _setUpFor;
    if (setUpFor != null) {
      return SetupDoneView(
        creditUnionName: setUpFor.creditUnionName,
        onContinue: _continue,
      );
    }
    return SetupCodeForm(
      controller: _code,
      busy: _busy,
      error: _error,
      notice: provisioning.setupNotice,
      onSubmit: _submit,
      onChanged: () {
        if (_error != null) {
          setState(() => _error = null);
        }
      },
    );
  }
}
