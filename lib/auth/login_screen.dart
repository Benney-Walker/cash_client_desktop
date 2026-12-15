import 'package:flutter/material.dart';

import '../common/gradient_button.dart';
import '../common/labelled_field.dart';
import '../settings/app_info.dart';
import '../theme/app_gradients.dart';
import '../theme/app_status_colors.dart';
import 'brand_panel_layout.dart';
import 'sign_in_panel.dart';

/// Tries to sign in. Returns null on success, or a message to show the user.
typedef SignInHandler = Future<String?> Function(
  String staffId,
  String password,
);

/// Opens password reset for [staffId] (possibly empty). Returns null when it
/// opened, or a message to show the user.
typedef ForgotPasswordHandler = Future<String?> Function(String staffId);

/// The sign-in screen (option A1, light): the gradient panel with the shield
/// on the left, the form on the right, and the version line in the
/// bottom-right corner.
///
/// It only collects the staff ID and password and reports the outcome;
/// talking to the backend is up to [onSignIn].
///
/// "Forgot password?" sits under the password field (option R1, owner
/// decision 24 November 2026) and opens the backend's password reset page
/// in the browser; new staff set their first password there too.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.appInfo,
    this.creditUnionName = '',
    required this.onSignIn,
    this.onForgotPassword,
    this.notice,
  });

  final AppInfo appInfo;

  /// Shown under the app name on the panel, so staff can see which credit
  /// union this computer belongs to.
  final String creditUnionName;

  final SignInHandler onSignIn;

  /// Shows the "Forgot password?" link when set.
  final ForgotPasswordHandler? onForgotPassword;

  /// Shown above the form until the next sign-in attempt, for example to
  /// explain that the session ended.
  final String? notice;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _staffId = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;
  bool _busy = false;
  String? _error;
  late bool _showNotice = widget.notice != null;

  @override
  void dispose() {
    _staffId.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _forgotPassword() async {
    final open = widget.onForgotPassword;
    if (open == null || _busy) return;
    final error = await open(_staffId.text.trim());
    if (!mounted) return;
    setState(() {
      _error = error;
      if (error != null) _showNotice = false;
    });
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _busy = true;
      _error = null;
      _showNotice = false;
    });
    String? error;
    try {
      // Staff IDs are trimmed; passwords are sent exactly as typed.
      error = await widget.onSignIn(_staffId.text.trim(), _password.text);
    } catch (_) {
      error = "Couldn't sign in. Check your connection and try again.";
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandPanelLayout(
        panel: SignInPanel(
          subtitle: widget.creditUnionName.isEmpty
              ? SignInPanel.defaultSubtitle
              : widget.creditUnionName,
        ),
        footer: _Footer(appInfo: widget.appInfo),
        child: _buildForm(context),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onButton = AppGradients.of(context).onButton;
    final error = _error;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sign in',
            key: const Key('login.title'),
            style: textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Use your staff ID and password.',
            style:
                textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          if (_showNotice && widget.notice != null) ...[
            _NoticeBanner(message: widget.notice!),
            const SizedBox(height: 16),
          ],
          if (error != null) ...[
            _ErrorBanner(message: error),
            const SizedBox(height: 16),
          ],
          LabelledField(
            label: 'Staff ID',
            child: TextFormField(
              key: const Key('login.staffId'),
              controller: _staffId,
              autofocus: true,
              enabled: !_busy,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Enter your staff ID'
                  : null,
            ),
          ),
          const SizedBox(height: 20),
          LabelledField(
            label: 'Password',
            child: TextFormField(
              key: const Key('login.password'),
              controller: _password,
              obscureText: _obscurePassword,
              enabled: !_busy,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Tooltip(
                    message:
                        _obscurePassword ? 'Show password' : 'Hide password',
                    child: TextButton(
                      key: const Key('login.togglePassword'),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      child: Text(_obscurePassword ? 'Show' : 'Hide'),
                    ),
                  ),
                ),
              ),
              validator: (value) =>
                  (value == null || value.isEmpty) ? 'Enter your password' : null,
            ),
          ),
          if (widget.onForgotPassword != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Tooltip(
                message: 'Opens the password reset page in your browser',
                child: TextButton(
                  key: const Key('login.forgotPassword'),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  onPressed: _busy ? null : _forgotPassword,
                  child: const Text('Forgot password?'),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          GradientButton(
            key: const Key('login.signIn'),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: onButton,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('Signing in…'),
                    ],
                  )
                : const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Announced by screen readers as soon as it appears.
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('login.error'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, size: 20, color: scheme.onErrorContainer),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A neutral message, such as "your session has ended". Not an error, so it
/// uses the neutral status colours, with an icon as well as text.
class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final status = AppStatusColors.of(context);

    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('login.notice'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: status.neutralContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: status.neutral),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: status.neutral),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.appInfo});

  final AppInfo appInfo;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Version ${appInfo.versionLabel} · Powered by Bynex Labs',
      key: const Key('login.footer'),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
    );
  }
}
