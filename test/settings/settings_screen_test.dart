import 'package:cash_client_desktop/auth/auth_session.dart';
import 'package:cash_client_desktop/common/brand_switch.dart';
import 'package:cash_client_desktop/settings/app_info.dart';
import 'package:cash_client_desktop/settings/settings_screen.dart';
import 'package:cash_client_desktop/settings/theme_choice_tiles.dart';
import 'package:cash_client_desktop/settings/theme_controller.dart';
import 'package:cash_client_desktop/shell/sidebar_controller.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  late MemoryThemeModeStore themeStore;
  late ThemeController theme;
  late MemorySidebarStateStore sidebarStore;
  late SidebarController sidebar;

  late int signOuts;

  Future<void> pumpSettings(
    WidgetTester tester, {
    ThemeMode? saved,
    bool? rememberSidebar,
    AuthSession session = adminSession,
    AppInfo appInfo = testAppInfo,
  }) async {
    // Tall enough that every card is on screen without scrolling.
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    themeStore = MemoryThemeModeStore(saved);
    theme = ThemeController(themeStore);
    await theme.load();
    sidebarStore = MemorySidebarStateStore(remember: rememberSidebar);
    sidebar = SidebarController(sidebarStore);
    await sidebar.load();

    signOuts = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SettingsScreen(
            session: session,
            onSignOut: () => signOuts++,
            theme: theme,
            sidebar: sidebar,
            appInfo: appInfo,
          ),
        ),
      ),
    );
  }

  ThemeChoiceTiles picker(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('settings.themeMode')));

  BrandSwitch rememberSwitch(WidgetTester tester) => tester.widget(
        find.descendant(
          of: find.byKey(const Key('settings.rememberSidebar')),
          matching: find.byType(BrandSwitch),
        ),
      );

  testWidgets('shows Account, Appearance and About in that order',
      (tester) async {
    await pumpSettings(tester);

    double top(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
    expect(top('settings.account'), lessThan(top('settings.appearance')));
    expect(top('settings.appearance'), lessThan(top('settings.about')));
    // Password reset is kept out of the app for now.
    expect(find.text('Password'), findsNothing);
  });

  testWidgets('Account shows the name, role and staff ID', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Kofi Mensah'), findsOneWidget);
    expect(find.text('Manager · STF0012'), findsOneWidget);
    expect(find.text('KM'), findsOneWidget);
  });

  testWidgets('Account shows Agent for an agent', (tester) async {
    await pumpSettings(
      tester,
      session: const AuthSession(
        staffId: 'STF0020',
        staffName: 'EFUA ASANTE',
        roles: ['AGENT'],
        accessToken: 'a',
        refreshToken: 'r',
      ),
    );

    expect(find.text('Agent · STF0020'), findsOneWidget);
  });

  testWidgets('Sign out calls back', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.byKey(const Key('settings.signOut')));

    expect(signOuts, 1);
  });

  testWidgets('shows the three theme choices with the current one selected',
      (tester) async {
    await pumpSettings(tester);

    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(picker(tester).selected, ThemeMode.system);
    expect(find.textContaining("computer's light or dark"), findsOneWidget);
  });

  testWidgets('shows a saved theme choice as selected', (tester) async {
    await pumpSettings(tester, saved: ThemeMode.light);

    expect(picker(tester).selected, ThemeMode.light);
    expect(find.text('Always light.'), findsOneWidget);
  });

  testWidgets('choosing dark applies and saves it', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(theme.mode, ThemeMode.dark);
    expect(themeStore.mode, ThemeMode.dark);
    expect(picker(tester).selected, ThemeMode.dark);
    expect(find.text('Always dark.'), findsOneWidget);
  });

  testWidgets('each theme choice is at least 48dp tall', (tester) async {
    await pumpSettings(tester);

    for (final mode in ThemeMode.values) {
      final tile = find.byKey(Key('settings.theme.${mode.name}'));
      expect(tester.getSize(tile).height,
          greaterThanOrEqualTo(AppTheme.minTouchTarget));
    }
  });

  testWidgets('remember sidebar state is on for a new installation',
      (tester) async {
    await pumpSettings(tester);

    expect(rememberSwitch(tester).value, isTrue);
    expect(find.text('Remember open or closed'), findsOneWidget);
  });

  testWidgets('tapping the row turns remembering off and saves it',
      (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Remember open or closed'));
    await tester.pumpAndSettle();

    expect(sidebar.remember, isFalse);
    expect(sidebarStore.remember, isFalse);
    expect(rememberSwitch(tester).value, isFalse);
  });

  testWidgets('tapping the switch itself also toggles it', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(sidebar.remember, isFalse);
  });

  testWidgets('Theme and Sidebar are cards side by side', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Sidebar'), findsOneWidget);
    final theme = tester.getTopLeft(find.byKey(const Key('settings.themeCard')));
    final sidebarCard =
        tester.getTopLeft(find.byKey(const Key('settings.sidebar')));
    expect(theme.dy, sidebarCard.dy);
    expect(theme.dx, lessThan(sidebarCard.dx));
  });

  testWidgets('shows a saved off choice', (tester) async {
    await pumpSettings(tester, rememberSidebar: false);

    expect(rememberSwitch(tester).value, isFalse);
  });

  testWidgets('About shows the version without the build or the server',
      (tester) async {
    await pumpSettings(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('settings.version')),
        matching: find.text('Cash Client 1.0.0'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('build'), findsNothing);
    expect(find.text('https://api.test.example'), findsNothing);
  });

  testWidgets('About leads with the credit union once the computer is set up',
      (tester) async {
    await pumpSettings(
      tester,
      appInfo: testAppInfo.forCreditUnion(
        name: 'Tarkwa Credit Union',
        serverUrl: 'https://api.tarkwacu.com',
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(const Key('settings.creditUnion')),
        matching: find.text('Tarkwa Credit Union'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.byKey(const Key('settings.creditUnion'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('settings.version'))).dy),
    );
    expect(find.text('https://api.tarkwacu.com'), findsNothing);
  });

  testWidgets('About leaves the credit union out before setup',
      (tester) async {
    await pumpSettings(tester);

    expect(find.byKey(const Key('settings.creditUnion')), findsNothing);
  });
}
