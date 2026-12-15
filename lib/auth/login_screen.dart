import 'package:flutter/material.dart';

import '../settings/app_info.dart';
import 'login_screen_state.dart';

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
  State<LoginScreen> createState() => LoginScreenState();
}
