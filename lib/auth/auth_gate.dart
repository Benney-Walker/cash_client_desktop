import 'package:flutter/material.dart';

import '../api/apis.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import '../shell/sidebar_controller.dart';
import 'auth_gate_state.dart';
import 'password_reset_link.dart';
import 'profile_controller.dart';
import 'session_manager.dart';

/// Shows the sign-in screen or the signed-in app, and switches between them
/// whenever the session changes, including when the backend ends it.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.sessions,
    this.profile,
    required this.apis,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
    this.passwordResetUrl,
    this.creditUnionName = '',
    this.openInBrowser = openUrlInBrowser,
  });

  final SessionManager sessions;
  final ProfileController? profile;
  final Apis apis;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;

  /// The credit union's password reset website that "Forgot password?"
  /// opens, from the signed config; null when there's none.
  final String? passwordResetUrl;

  /// Shown on the sign-in screen and printed on receipts; empty before
  /// this computer is set up (and in tests).
  final String creditUnionName;

  /// Replaced in tests; the real one opens the default browser.
  final OpenInBrowser openInBrowser;

  @override
  State<AuthGate> createState() => AuthGateState();
}
