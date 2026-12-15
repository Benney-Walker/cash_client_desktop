import 'package:flutter/material.dart';

import '../auth/auth_session.dart';
import '../shell/section_page.dart';
import '../shell/sidebar_controller.dart';
import 'about_section.dart';
import 'account_section.dart';
import 'app_info.dart';
import 'appearance_section.dart';
import 'settings_section.dart';
import 'theme_controller.dart';

/// Settings (chosen design 19 C): one 720 px column of parts, each under a
/// small capital heading with a hairline below it.
///
/// The agreed order is Account, Password, Appearance, About. Password reset
/// is kept out of the app for now (owner decision 13 November 2026), so
/// there's no Password card.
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

  static const double _maxContentWidth = 720;
  static const double _gap = 20;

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
            title: 'Account',
            child: AccountSection(
              session: session,
              branchName: branchName,
              onSignOut: onSignOut,
            ),
          ),
          const SizedBox(height: _gap),
          SettingsSection(
            key: const Key('settings.appearance'),
            title: 'Appearance',
            child: AppearanceSection(theme: theme, sidebar: sidebar),
          ),
          const SizedBox(height: _gap),
          SettingsSection(
            key: const Key('settings.about'),
            title: 'About',
            child: AboutSection(appInfo: appInfo),
          ),
        ],
      ),
    );
  }
}
