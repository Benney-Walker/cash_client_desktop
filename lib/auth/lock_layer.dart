import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import '../common/gradient_button.dart';
import '../common/initials_avatar.dart';
import '../common/labelled_field.dart';
import '../common/names.dart';
import '../theme/app_gradients.dart';
import 'auth_session.dart';
import 'brand_panel_layout.dart';
import 'inactivity_lock.dart';
import 'profile_controller.dart';
import 'session_manager.dart';
import 'sign_in.dart';
import 'sign_in_panel.dart';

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
  State<LockLayer> createState() => _LockLayerState();
}

class _LockLayerState extends State<LockLayer> {
  @override
  void initState() {
    super.initState();
    widget.sessions.addListener(_onSessionChanged);
    HardwareKeyboard.instance.addHandler(_onKey);
    _onSessionChanged();
  }

  @override
  void dispose() {
    widget.sessions.removeListener(_onSessionChanged);
    HardwareKeyboard.instance.removeHandler(_onKey);
    // Nothing is left to watch once the app is gone.
    widget.lock.stop();
    super.dispose();
  }

  void _onSessionChanged() {
    final signedIn = widget.sessions.session != null;
    if (signedIn && !widget.lock.running) {
      widget.lock.start();
    } else if (!signedIn && widget.lock.running) {
      widget.lock.stop();
    }
  }

  // Never consumes the key; it only notes that someone is there.
  bool _onKey(KeyEvent event) {
    widget.lock.recordActivity();
    return false;
  }

  void _onPointer(PointerEvent event) => widget.lock.recordActivity();

  Future<String?> _unlock(String password) async {
    final session = widget.sessions.session;
    if (session == null) return null;
    try {
      await widget.sessions.signIn(
        staffId: session.staffId,
        password: password,
      );
      widget.lock.unlock();
      return null;
    } on NotOfficeStaffException {
      // Their roles changed while the app was locked: they can't carry on.
      widget.sessions.signOut();
      return null;
    } on ApiException catch (e) {
      if (e.failure == ApiFailure.unauthorized) {
        return 'Wrong password. Try again. Too many wrong passwords in a row '
            'lock the account.';
      }
      if (isAccountLocked(e)) {
        // The lock card can't help a locked account: sign out and say why
        // on the sign-in screen (owner decision 24 November 2026).
        widget.sessions.signOut(notice: lockedAccountMessage(e));
        return null;
      }
      return signInErrorMessage(e);
    } catch (e) {
      return signInErrorMessage(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointer,
      onPointerMove: _onPointer,
      onPointerHover: _onPointer,
      onPointerSignal: _onPointer,
      child: ListenableBuilder(
        listenable: Listenable.merge(
          [widget.sessions, widget.lock, if (widget.profile != null) widget.profile!],
        ),
        builder: (context, child) {
          final session = widget.sessions.session;
          final locked = widget.lock.locked && session != null;
          return Stack(
            children: [
              // The app stays visible but out of reach while locked.
              IgnorePointer(
                ignoring: locked,
                child: ExcludeFocus(
                  excluding: locked,
                  child: ExcludeSemantics(excluding: locked, child: child!),
                ),
              ),
              if (locked)
                Positioned.fill(
                  child: _LockScreen(
                    creditUnionName: widget.creditUnionName,
                    session: session,
                    branchName: widget.profile?.branchName,
                    timeout: widget.lock.timeout,
                    onUnlock: _unlock,
                    onSignOut: widget.sessions.signOut,
                  ),
                ),
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// The lock (chosen design 04 B): the sign-in layout, with the app hidden
/// behind it until the password is entered.
class _LockScreen extends StatelessWidget {
  const _LockScreen({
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
              child: _LockCard(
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

class _LockCard extends StatefulWidget {
  const _LockCard({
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
  State<_LockCard> createState() => _LockCardState();
}

class _LockCardState extends State<_LockCard> {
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
    final gradients = AppGradients.of(context);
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
          GradientButton(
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
                          color: gradients.onButton,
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
