import 'package:flutter/material.dart';

import '../api/apis.dart';
import '../auth/auth_gate.dart';
import '../auth/inactivity_lock.dart';
import '../auth/lock_layer.dart';
import '../auth/profile_controller.dart';
import '../auth/session_manager.dart';
import '../config/app_config.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import '../shell/sidebar_controller.dart';
import '../theme/app_theme.dart';

/// The app for one credit union: sign-in, the inactivity lock and the
/// signed-in shell.
class CashClientApp extends StatelessWidget {
  const CashClientApp({
    super.key,
    required this.sessions,
    this.profile,
    required this.apis,
    required this.lock,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
    this.creditUnionName = '',
    this.passwordResetUrl,
  });

  final SessionManager sessions;
  final ProfileController? profile;
  final Apis apis;
  final InactivityLock lock;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;

  /// From the signed config: shown on the sign-in screen and printed on
  /// receipts.
  final String creditUnionName;

  /// The credit union's password reset website, from the signed config;
  /// "Forgot password?" opens it.
  final String? passwordResetUrl;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: theme,
      builder: (context, _) => MaterialApp(
        title: 'Cash Client',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: theme.mode,
        // Above the navigator, so the lock covers dialogs as well as pages.
        builder: (context, child) => LockLayer(
          sessions: sessions,
          profile: profile,
          lock: lock,
          creditUnionName: creditUnionName.isEmpty
              ? AppConfig.creditUnionName
              : creditUnionName,
          child: child!,
        ),
        home: AuthGate(
          sessions: sessions,
          profile: profile,
          apis: apis,
          theme: theme,
          sidebar: sidebar,
          appInfo: appInfo,
          passwordResetUrl: passwordResetUrl,
          creditUnionName: creditUnionName,
        ),
      ),
    );
  }
}
