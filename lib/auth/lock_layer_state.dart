import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api/api_exception.dart';
import 'lock_layer.dart';
import 'lock_screen.dart';
import 'sign_in.dart';

/// The state of [LockLayer].
class LockLayerState extends State<LockLayer> {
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
                  child: LockScreen(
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
