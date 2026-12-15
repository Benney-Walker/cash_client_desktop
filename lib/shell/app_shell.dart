import 'package:flutter/material.dart';

import '../api/apis.dart';
import '../auth/auth_session.dart';
import '../auth/profile_controller.dart';
import '../config/app_config.dart';
import '../settings/app_info.dart';
import '../settings/theme_controller.dart';
import 'app_shell_state.dart';
import 'sidebar_controller.dart';

/// The main window layout: the collapsible grouped sidebar (chosen design
/// 05 C) and the selected section's page beside it.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.session,
    this.profile,
    required this.onSignOut,
    required this.apis,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
    this.creditUnionName = AppConfig.creditUnionName,
    this.showMapTiles = true,
  });

  final AuthSession session;

  /// The signed-in staff member's profile, for their branch.
  final ProfileController? profile;
  final VoidCallback onSignOut;
  final Apis apis;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;

  /// Printed at the top of receipts.
  final String creditUnionName;

  /// Off in tests, so the Collectors map downloads no tiles.
  final bool showMapTiles;

  @override
  State<AppShell> createState() => AppShellState();
}
