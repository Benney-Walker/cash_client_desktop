import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../shell/section_page.dart';
import '../shell/sidebar_controller.dart';
import 'about_section.dart';
import 'account_section.dart';
import 'app_info.dart';
import 'appearance_section.dart';
import 'settings_section.dart';
import 'sidebar_section.dart';
import 'theme_controller.dart';

/// Settings (chosen design A, 29 December 2026): an Account card across
/// the top with Sign out, the Theme and Sidebar cards side by side, and
/// the credit union with the app's version at the bottom.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.session,
    this.branchName,
    required this.onSignOut,
    required this.theme,
    required this.sidebar,
    required this.appInfo,
  });

  final AuthSession session;

  /// From the staff member's profile; null until it's read.
  final String? branchName;
  final VoidCallback onSignOut;
  final ThemeController theme;
  final SidebarController sidebar;
  final AppInfo appInfo;

  static const double _maxContentWidth = 880;
  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      title: 'Settings',
      maxContentWidth: _maxContentWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingsSection(
            key: const Key('settings.account'),
            child: AccountSection(
              session: session,
              branchName: branchName,
              onSignOut: onSignOut,
            ),
          ),
          const SizedBox(height: _gap),
          IntrinsicHeight(
            key: const Key('settings.appearance'),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SettingsSection(
                    key: const Key('settings.themeCard'),
                    title: 'Theme',
                    child: AppearanceSection(theme: theme),
                  ),
                ),
                const SizedBox(width: _gap),
                Expanded(
                  child: SettingsSection(
                    key: const Key('settings.sidebar'),
                    title: 'Sidebar',
                    child: SidebarSection(sidebar: sidebar),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: _gap),
          SettingsSection(
            key: const Key('settings.about'),
            child: AboutSection(appInfo: appInfo),
          ),
        ],
      ),
    );
  }
}
