import 'package:flutter/material.dart';

import '../common/initials_avatar.dart';
import '../common/labelled_field.dart';
import '../common/main_button.dart';
import '../common/names.dart';
import 'lock_card.dart';

/// The state of [LockCard].
class LockCardState extends State<LockCard> {
  static const double _gap = 20;
  static const double _avatarSize = 48;

  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onUnlock(_password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
      if (error != null) _password.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final scheme = theme.colorScheme;
    final role = widget.session.role;
    final error = _error;

    return Form(
      key: _formKey,
      child: Column(
        key: const Key('lock.card'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Locked', style: textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Locked after ${widget.timeout.inMinutes} minutes without '
            'activity. Enter your password to carry on.',
            style: textTheme.bodyLarge
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: _gap),
          Row(
            children: [
              InitialsAvatar(
                name: widget.session.staffName,
                size: _avatarSize,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName(widget.session.staffName),
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      [
                        if (role != null) role.label,
                        'Staff ID ${widget.session.staffId}',
                        if (widget.branchName != null)
                          '${widget.branchName!} branch',
                      ].join(' · '),
                      key: const Key('lock.staffDetails'),
                      style: textTheme.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: _gap),
          if (error != null) ...[
            Semantics(
              liveRegion: true,
              child: Container(
                key: const Key('lock.error'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline,
                        size: 18, color: scheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error,
                        style: textTheme.bodyMedium
                            ?.copyWith(color: scheme.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          LabelledField(
            label: 'Password',
            child: TextFormField(
              key: const Key('lock.password'),
              controller: _password,
              autofocus: true,
              obscureText: _obscure,
              enabled: !_busy,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Tooltip(
                    message: _obscure ? 'Show password' : 'Hide password',
                    child: TextButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      child: Text(_obscure ? 'Show' : 'Hide'),
                    ),
                  ),
                ),
              ),
              validator: (value) => (value == null || value.isEmpty)
                  ? 'Enter your password'
                  : null,
            ),
          ),
          const SizedBox(height: _gap),
          MainButton(
            key: const Key('lock.unlock'),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text('Unlocking…'),
                    ],
                  )
                : const Text('Unlock'),
          ),
          const SizedBox(height: 8),
          Align(
            child: TextButton(
              key: const Key('lock.signOut'),
              onPressed: _busy ? null : widget.onSignOut,
              child: const Text('Not you? Sign out'),
            ),
          ),
        ],
      ),
    );
  }
}
