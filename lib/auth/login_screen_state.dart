import 'package:flutter/material.dart';

import '../common/labelled_field.dart';
import '../common/main_button.dart';
import 'brand_panel_layout.dart';
import 'login_screen.dart';
import 'sign_in_error_banner.dart';
import 'sign_in_footer.dart';
import 'sign_in_notice.dart';
import 'sign_in_panel.dart';

/// The state of [LoginScreen].
class LoginScreenState extends State<LoginScreen> {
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
        footer: SignInFooter(appInfo: widget.appInfo),
        child: _buildForm(context),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onButton = Theme.of(context).colorScheme.onPrimary;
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
            SignInNotice(message: widget.notice!),
            const SizedBox(height: 16),
          ],
          if (error != null) ...[
            SignInErrorBanner(message: error),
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
          MainButton(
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
