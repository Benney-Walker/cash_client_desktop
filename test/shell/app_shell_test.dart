import 'package:cash_client_desktop/api/server_ping_api.dart';
import 'package:cash_client_desktop/auth/auth_session.dart';
import 'package:cash_client_desktop/auth/profile_controller.dart';
import 'package:cash_client_desktop/auth/session_manager.dart';
import 'package:cash_client_desktop/auth/staff_profile.dart';
import 'package:cash_client_desktop/settings/theme_controller.dart';
import 'package:cash_client_desktop/shell/app_section.dart';
import 'package:cash_client_desktop/shell/app_shell.dart';
import 'package:cash_client_desktop/shell/app_shell_state.dart';
import 'package:cash_client_desktop/shell/sidebar.dart';
import 'package:cash_client_desktop/shell/sidebar_controller.dart';
import 'package:cash_client_desktop/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/fakes.dart';

void main() {
  late MemorySidebarStateStore sidebarStore;

  Future<void> pumpShell(
    WidgetTester tester, {
    bool? savedExpanded,
    AuthSession session = adminSession,
    ProfileController? profile,
    Size windowSize = const Size(1280, 900),
    FakeFinancialSettingsBackend? financialSettings,
    ServerPingApi? serverPing,
  }) async {
    // A laptop screen tall enough for every sidebar item; the 720-pixel
    // minimum window has its own test, where the sidebar scrolls.
    tester.view.physicalSize = windowSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    sidebarStore = MemorySidebarStateStore(expanded: savedExpanded);
    final sidebar = SidebarController(sidebarStore);
    await sidebar.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AppShell(
          session: session,
          profile: profile,
          onSignOut: () {},
          apis: fakeApis(
            financialSettings: financialSettings,
            serverPing: serverPing,
          ),
          theme: ThemeController(MemoryThemeModeStore()),
          sidebar: sidebar,
          appInfo: testAppInfo,
          creditUnionName: 'Tarkwa Credit Union',
        ),
      ),
    );
  }

  Sidebar sidebar(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('shell.sidebar')));

  testWidgets('opens on the dashboard with the sidebar expanded',
      (tester) async {
    await pumpShell(tester);

    expect(sidebar(tester).expanded, isTrue);
    expect(sidebar(tester).selected, AppSection.dashboard);
    expect(find.byKey(const Key('page.dashboard')), findsOneWidget);
    expect(find.text('Cash Client'), findsOneWidget);
  });

  testWidgets("the credit union's name leads, the app's name small under it",
      (tester) async {
    await pumpShell(tester);

    final union = tester.widget<Text>(find.byKey(const Key('shell.creditUnion')));
    final app = tester.widget<Text>(find.byKey(const Key('shell.appName')));
    expect(union.data, 'Tarkwa Credit Union');
    expect(app.data, 'Cash Client');
    expect(union.style!.fontSize!, greaterThan(app.style!.fontSize!));
    expect(
      tester.getTopLeft(find.byKey(const Key('shell.creditUnion'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('shell.appName'))).dy),
    );
  });

  testWidgets('lists every section in its group order', (tester) async {
    await pumpShell(tester);

    expect(sidebar(tester).sections, AppSection.values);
    for (final section in AppSection.values) {
      expect(find.text(section.label), findsWidgets, reason: section.label);
    }
  });

  testWidgets('selecting a section shows its page', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();

    expect(sidebar(tester).selected, AppSection.members);
    expect(find.byKey(const Key('page.members')), findsOneWidget);
    expect(find.byKey(const Key('page.dashboard')), findsNothing);
  });

  testWidgets('every section has its screen now', (tester) async {
    await pumpShell(tester);

    for (final section in AppSection.values) {
      await tester.tap(find.text(section.label).first);
      await tester.pumpAndSettle();
      expect(find.text('Not built yet'), findsNothing, reason: section.label);
    }
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('page.loans')), findsOneWidget);
  });

  testWidgets('a dashboard card opens its page and tab', (tester) async {
    await pumpShell(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dashboard.card.memberUpdates')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('page.approvals')), findsOneWidget);
    expect(sidebar(tester).selected, AppSection.approvals);
    final tabs = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabs.controller!.index, 1);

    // From the sidebar, Approvals opens on its first tab again.
    await tester.tap(find.text('Members'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    expect(tester.widget<TabBar>(find.byType(TabBar)).controller!.index, 0);
  });

  testWidgets('Staff opens the staff page with Add staff', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Staff'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('page.staff')), findsOneWidget);
    expect(find.byKey(const Key('staff.add')), findsOneWidget);
  });

  testWidgets('at the smallest window the sidebar scrolls to Settings',
      (tester) async {
    await pumpShell(tester, windowSize: const Size(1280, 720));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings.themeMode')), findsOneWidget);
  });

  testWidgets('settings opens the theme choice', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings.themeMode')), findsOneWidget);
  });

  testWidgets('the sidebar collapses to icons with tooltips and expands again',
      (tester) async {
    await pumpShell(tester);

    await tester.tap(find.byKey(const Key('shell.toggleSidebar')));
    await tester.pumpAndSettle();

    expect(sidebar(tester).expanded, isFalse);
    expect(find.byTooltip('Members'), findsOneWidget);
    expect(find.byTooltip('Expand sidebar'), findsOneWidget);

    await tester.tap(find.byKey(const Key('shell.toggleSidebar')));
    await tester.pumpAndSettle();

    expect(sidebar(tester).expanded, isTrue);
    expect(find.text('Cash Client'), findsOneWidget);
  });

  testWidgets('collapsing is saved for next time', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.byKey(const Key('shell.toggleSidebar')));
    await tester.pumpAndSettle();

    expect(sidebarStore.expanded, isFalse);
  });

  testWidgets('opens collapsed when it was left collapsed', (tester) async {
    await pumpShell(tester, savedExpanded: false);

    expect(sidebar(tester).expanded, isFalse);
  });

  testWidgets('settings shows the remember switch and About', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('settings.rememberSidebar')), findsOneWidget);
    expect(find.byKey(const Key('settings.about')), findsOneWidget);
  });

  group('roles (Phase 6)', () {
    List<String> labels(WidgetTester tester) => [
          for (final section in sidebar(tester).sections) section.label,
        ];

    testWidgets('agents see Approvals but not Branches or Financial settings',
        (tester) async {
      await pumpShell(tester, session: agentSession);

      expect(labels(tester), contains('Approvals'));
      expect(
        labels(tester),
        [for (final s in AppSection.visibleTo(StaffRole.agent)) s.label],
      );
      expect(labels(tester), isNot(contains('Branches')));
      expect(labels(tester), isNot(contains('Financial settings')));
      expect(labels(tester), hasLength(AppSection.values.length - 2));

      await tester.tap(find.text('Staff'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page.staff')), findsOneWidget);
    });

    testWidgets('managers see Approvals', (tester) async {
      await pumpShell(tester);

      expect(labels(tester), contains('Approvals'));
      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page.approvals')), findsOneWidget);
    });

    testWidgets('managers see Branches', (tester) async {
      await pumpShell(tester);

      expect(labels(tester), contains('Branches'));
      await tester.tap(find.text('Branches'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page.branches')), findsOneWidget);
    });

    testWidgets('managers see Financial settings', (tester) async {
      await pumpShell(tester);

      expect(labels(tester), contains('Financial settings'));
      await tester.tap(find.text('Financial settings'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('page.financialSettings')), findsOneWidget);
    });

    Future<ProfileController> signedIn(List<String> roles) async {
      final auth = FakeRefreshApi(FakeRefreshApi.refuses(), loginRoles: roles);
      final sessions = SessionManager(api: auth.api);
      final profile = ProfileController(
        sessions: sessions,
        fetch: () async => StaffProfile(
          staffId: 'STF0020',
          roles: roles.toSet(),
          branchName: 'Tarkwa',
        ),
      );
      await sessions.signIn(staffId: 'STF0020', password: 'x');
      return profile;
    }

    testWidgets('agents see their branch on branch pages and in Settings',
        (tester) async {
      final profile = await signedIn(['AGENT']);
      await pumpShell(tester, session: agentSession, profile: profile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Staff'));
      await tester.pumpAndSettle();
      expect(find.text('Tarkwa branch only'), findsOneWidget);

      await tester.tap(find.text('Daily submissions'));
      await tester.pumpAndSettle();
      expect(find.text('Tarkwa branch only'), findsOneWidget);

      await tester.tap(find.text('Members'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('branchScope')), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('settings.branch')), findsOneWidget);
      expect(find.text('Tarkwa branch'), findsOneWidget);
    });

    testWidgets('managers get no branch chip but see their branch',
        (tester) async {
      final profile = await signedIn(['MANAGER']);
      await pumpShell(tester, profile: profile);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Staff'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('branchScope')), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Tarkwa branch'), findsOneWidget);
    });
  });

  group('financial settings not set yet', () {
    FakeFinancialSettingsBackend unset() =>
        FakeFinancialSettingsBackend()
          ..settings = FakeFinancialSettingsBackend.unsetJson();
    Finder key(String name) => find.byKey(Key(name));

    testWidgets('a Manager is reminded and taken to Financial settings',
        (tester) async {
      await pumpShell(tester, financialSettings: unset());
      await tester.pumpAndSettle();

      expect(key('settingsReminder'), findsOneWidget);
      await tester.tap(key('settingsReminder.go'));
      await tester.pumpAndSettle();

      expect(key('page.financialSettings'), findsOneWidget);
      expect(key('feesAndLimits.notSet'), findsOneWidget);
      expect(key('settingsNotSet'), findsNothing);
    });

    testWidgets('after Later the bar stays until the settings are saved',
        (tester) async {
      await pumpShell(tester, financialSettings: unset());
      await tester.pumpAndSettle();
      await tester.tap(key('settingsReminder.later'));
      await tester.pumpAndSettle();

      expect(key('page.dashboard'), findsOneWidget);
      expect(key('settingsNotSet'), findsOneWidget);

      await tester.tap(key('settingsNotSet.setNow'));
      await tester.pumpAndSettle();
      expect(key('page.financialSettings'), findsOneWidget);

      await tester.tap(key('feesAndLimits.feeEnabled.off'));
      await tester.pumpAndSettle();
      for (final (field, value) in [
        ('minBalance', '20'),
        ('dailyLimit', '10000'),
        ('share', '50'),
        ('firstDeposit', '100'),
        ('months', '3'),
      ]) {
        await tester.enterText(key('feesAndLimits.$field'), value);
      }
      await tester.ensureVisible(key('feesAndLimits.save'));
      await tester.tap(key('feesAndLimits.save'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dashboard'));
      await tester.pumpAndSettle();
      expect(key('settingsNotSet'), findsNothing);
    });

    testWidgets('an Agent gets the bar without a button and no pop-up',
        (tester) async {
      await pumpShell(
        tester,
        session: agentSession,
        financialSettings: unset(),
      );
      await tester.pumpAndSettle();

      expect(key('settingsReminder'), findsNothing);
      expect(key('settingsNotSet'), findsOneWidget);
      expect(key('settingsNotSet.setNow'), findsNothing);
      expect(
        find.textContaining('A manager must set the financial settings'),
        findsOneWidget,
      );
    });

    testWidgets('settings already set show no reminder', (tester) async {
      await pumpShell(tester);
      await tester.pumpAndSettle();

      expect(key('settingsReminder'), findsNothing);
      expect(key('settingsNotSet'), findsNothing);
    });
  });

  group('keeping the server awake', () {
    testWidgets('calls the server every 8 minutes until signed out',
        (tester) async {
      final calls = <String>[];
      final ping = ServerPingApi(
        baseUrl: testBaseUrl,
        client: MockClient((request) async {
          calls.add('${request.method} ${request.url.path}');
          expect(request.headers.containsKey('Authorization'), isFalse);
          return http.Response('{"status":"UP"}', 200);
        }),
      );
      await pumpShell(tester, serverPing: ping);
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.pump(AppShellState.keepAliveInterval);
      expect(calls, ['GET /actuator/health']);
      await tester.pump(AppShellState.keepAliveInterval);
      expect(calls, hasLength(2));

      await tester.pumpWidget(const SizedBox());
      await tester.pump(AppShellState.keepAliveInterval);
      expect(calls, hasLength(2));
    });

    testWidgets('a call that fails is let go and the next one still runs',
        (tester) async {
      var calls = 0;
      final ping = ServerPingApi(
        baseUrl: testBaseUrl,
        client: MockClient((request) async {
          calls++;
          throw http.ClientException('asleep');
        }),
      );
      await pumpShell(tester, serverPing: ping);
      await tester.pumpAndSettle();

      await tester.pump(AppShellState.keepAliveInterval);
      await tester.pump(AppShellState.keepAliveInterval);

      expect(calls, 2);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets("the dashboard's missed-days card opens the Not submitted tab",
      (tester) async {
    await pumpShell(tester);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dashboard.card.missedDays')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('page.submissions')), findsOneWidget);
    expect(find.byKey(const Key('sub.missedEmpty')), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily submissions'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sub.missedEmpty')), findsNothing);
  });
}
